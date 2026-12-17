// Crée le paiement CinetPay d'une commande et renvoie le lien de paiement.
// Secrets requis (Supabase > Edge Functions > Secrets) :
//   CINETPAY_API_KEY, CINETPAY_SITE_ID, EUR_RATE (ex. 1.05 pour USD, voir CURRENCY), CURRENCY (USD ou CDF), RETURN_URL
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
    const apikey = Deno.env.get("CINETPAY_API_KEY");
    const siteId = Deno.env.get("CINETPAY_SITE_ID");
    if (!apikey || !siteId) return json({ error: "paiement_non_configure" }, 503);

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

    // Texte vu par le client sur la page de paiement (sans caractères spéciaux # / $ _ &)
    const name = String(order.products?.name ?? "").replace(/[#\/$_&]/g, " ").trim().slice(0, 40);
    const description = `Achat sur CONNECT N GO${name ? " - " + name : ""} - paiement securise, le vendeur est paye apres reception du colis`;

    const notifyUrl = `${url}/functions/v1/cinetpay-notify`;
    const res = await fetch("https://api-checkout.cinetpay.com/v2/payment", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        apikey,
        site_id: siteId,
        transaction_id: transactionId,
        amount,
        currency,
        description,
        notify_url: notifyUrl,
        return_url: Deno.env.get("RETURN_URL") ?? notifyUrl,
        channels: "MOBILE_MONEY",
        lang: "fr",
        customer_name: "Client",
        customer_surname: "CONNECT N GO",
        metadata: order.id,
      }),
    });
    const body = await res.json();
    const payUrl = body?.data?.payment_url;
    if (!payUrl) return json({ error: "cinetpay", detail: body }, 502);
    return json({ payment_url: payUrl, amount, currency });
  } catch (e) {
    return json({ error: String(e) }, 500);
  }
});
