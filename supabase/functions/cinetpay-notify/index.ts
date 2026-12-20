// Webhook CinetPay (nouvelle API v1) : vérifie le paiement auprès de CinetPay puis marque la commande "payée".
// À déployer SANS vérification JWT (Verify JWT = désactivé), car appelé par CinetPay.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

Deno.serve(async (req) => {
  try {
    let payload: Record<string, unknown> = {};
    const q = new URL(req.url).searchParams;
    q.forEach((v, k) => (payload[k] = v));
    if (req.method === "POST") {
      const ct = req.headers.get("content-type") ?? "";
      if (ct.includes("json")) payload = { ...payload, ...(await req.json()) };
      else {
        const f = await req.formData();
        f.forEach((v, k) => (payload[k] = v));
      }
    }
    console.log("notify payload", JSON.stringify(payload));
    const ref = String(
      payload.merchant_transaction_id ?? payload.merchantTransactionId ?? payload.cpm_trans_id ?? "",
    );
    if (!ref) return new Response("OK", { status: 200 }); // simple ping

    const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
    const { data: order } = await admin.from("orders").select("*").eq("payment_ref", ref).maybeSingle();
    if (!order) return new Response("OK", { status: 200 });

    const apiKey = Deno.env.get("CINETPAY_API_KEY")!;
    const base = Deno.env.get("CINETPAY_BASE_URL") ??
      (apiKey.startsWith("sk_live_") ? "https://api.cinetpay.co" : "https://api.cinetpay.net");

    // On ne fait jamais confiance au webhook seul : on redemande le vrai statut à CinetPay.
    const loginRes = await fetch(`${base}/v1/oauth/login`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ api_key: apiKey, api_password: Deno.env.get("CINETPAY_API_PASSWORD") }),
    });
    const login = await loginRes.json();
    const token = login?.access_token ?? login?.data?.access_token;
    if (!token) return new Response("OK", { status: 200 });

    const res = await fetch(`${base}/v1/payment/${encodeURIComponent(ref)}`, {
      headers: { Authorization: `Bearer ${token}` },
    });
    const check = await res.json();
    console.log("status check", JSON.stringify(check));
    const status = String(
      check?.status ?? check?.details?.status ?? check?.data?.status ?? check?.data?.details?.status ?? "",
    ).toUpperCase();
    const paid = Number(check?.amount ?? check?.data?.amount ?? order.payment_amount ?? 0);
    const ok = (status === "SUCCESS" || status === "ACCEPTED") && paid >= Number(order.payment_amount ?? 0);

    if (ok && order.status === "pending_payment") {
      await admin.from("orders").update({ status: "paid", paid_at: new Date().toISOString() }).eq("id", order.id);
    }
    return new Response("OK", { status: 200 });
  } catch (e) {
    console.log("notify error", String(e));
    return new Response("OK", { status: 200 });
  }
});
