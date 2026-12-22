// Crée le paiement CinetPay (nouvelle API v1) d'une commande et renvoie le lien de paiement.
// Secrets requis (Supabase > Edge Functions > Secrets) :
//   CINETPAY_API_KEY (sk_test_... ou sk_live_...), CINETPAY_API_PASSWORD,
//   CURRENCY (USD ou CDF), EUR_RATE (ex. 1.05 pour USD), RETURN_URL
// Optionnel : CINETPAY_BASE_URL (sinon déduit du préfixe de la clé : sk_test_ = sandbox, sk_live_ = production)
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};
const json = (b: unknown, s = 200) =>
  new Response(JSON.stringify(b), { status: s, headers: { ...cors, "Content-Type": "application/json" } });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  try {
    const url = Deno.env.get("SUPABASE_URL")!;
    const apiKey = Deno.env.get("CINETPAY_API_KEY");
    const apiPassword = Deno.env.get("CINETPAY_API_PASSWORD");
    if (!apiKey || !apiPassword) return json({ error: "paiement_non_configure" }, 503);
    const base = Deno.env.get("CINETPAY_BASE_URL") ??
      (apiKey.startsWith("sk_live_") ? "https://api.cinetpay.co" : "https://api.cinetpay.net");

    const userClient = createClient(url, Deno.env.get("SUPABASE_ANON_KEY")!, {
      global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
    });
    const { data: u } = await userClient.auth.getUser();
    if (!u?.user) return json({ error: "connexion_requise" }, 401);

    const { order_id } = await req.json();
    const admin = createClient(url, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
    const { data: order } = await admin.from("orders").select("*, products(name)")
      .eq("id", order_id).eq("buyer_id", u.user.id).eq("status", "pending_payment").maybeSingle();
    if (!order) return json({ error: "commande_introuvable" }, 404);

    // Montant : le total est en euros ; conversion vers la devise de paiement.
    const currency = Deno.env.get("CURRENCY") ?? "USD";
    const rate = Number(Deno.env.get("EUR_RATE") ?? "1");
    let amount = Number(order.total) * rate;
    amount = currency === "USD" ? Math.ceil(amount) : Math.ceil(amount / 5) * 5;

    const transactionId = `CNG${Date.now()}${Math.floor(Math.random() * 1000)}`;
    await admin.from("orders").update({ payment_ref: transactionId, payment_amount: amount, payment_currency: currency })
      .eq("id", order.id);

    // 1) Connexion : on échange clé + mot de passe API contre un jeton.
    const loginRes = await fetch(`${base}/v1/oauth/login`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ api_key: apiKey, api_password: apiPassword }),
    });
    const login = await loginRes.json();
    const token = login?.access_token ?? login?.data?.access_token;
    if (!token) {
      let ip = "inconnue";
      try { ip = (await (await fetch("https://api.ipify.org")).text()).trim(); } catch (_) {}
      return json({ error: "cinetpay_login", detail: login, ip_sortante: ip }, 502);
    }

    // 2) Création du paiement. Texte vu par le client sur la page de paiement.
    const name = String(order.products?.name ?? "").replace(/[#\/$_&]/g, " ").trim().slice(0, 40);
    const designation = `Achat sur CONNECT N GO${name ? " - " + name : ""} - paiement securise, le vendeur est paye apres reception du colis`;
    const notifyUrl = `${url}/functions/v1/cinetpay-notify`;
    const back = Deno.env.get("RETURN_URL") ?? notifyUrl;
    const email = u.user.email ?? "client@connectngo.app";

    const res = await fetch(`${base}/v1/payment`, {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: `Bearer ${token}` },
      body: JSON.stringify({
        currency,
        merchant_transaction_id: transactionId,
        amount,
        lang: "fr",
        designation,
        client_email: email,
        client_first_name: "Client",
        client_last_name: "CONNECT N GO",
        success_url: back,
        failed_url: back,
        notify_url: notifyUrl,
        direct_pay: false,
      }),
    });
    const body = await res.json();
    const payUrl = body?.payment_url ?? body?.paymentUrl ?? body?.data?.payment_url ?? body?.data?.paymentUrl;
    if (!payUrl) return json({ error: "cinetpay", detail: body }, 502);
    return json({ payment_url: payUrl, amount, currency });
  } catch (e) {
    return json({ error: String(e) }, 500);
  }
});
