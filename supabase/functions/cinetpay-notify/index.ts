// Webhook CinetPay : vérifie le paiement auprès de CinetPay puis marque la commande "payée".
// À déployer SANS vérification JWT (Verify JWT = désactivé), car appelé par CinetPay.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

Deno.serve(async (req) => {
  try {
    let transId = new URL(req.url).searchParams.get("cpm_trans_id") ?? "";
    if (req.method === "POST") {
      const ct = req.headers.get("content-type") ?? "";
      if (ct.includes("json")) transId = (await req.json())?.cpm_trans_id ?? transId;
      else transId = ((await req.formData()).get("cpm_trans_id") as string) ?? transId;
    }
    if (!transId) return new Response("OK", { status: 200 }); // simple ping de CinetPay

    const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
    const { data: order } = await admin.from("orders").select("*").eq("payment_ref", transId).maybeSingle();
    if (!order) return new Response("OK", { status: 200 });

    // Toujours vérifier le vrai statut auprès de CinetPay (on ne fait pas confiance au webhook seul).
    const res = await fetch("https://api-checkout.cinetpay.com/v2/payment/check", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        apikey: Deno.env.get("CINETPAY_API_KEY"),
        site_id: Deno.env.get("CINETPAY_SITE_ID"),
        transaction_id: transId,
      }),
    });
    const check = await res.json();
    const ok = check?.data?.status === "ACCEPTED" &&
      Number(check?.data?.amount) >= Number(order.payment_amount ?? 0);

    if (ok && order.status === "pending_payment") {
      await admin.from("orders").update({ status: "paid", paid_at: new Date().toISOString() }).eq("id", order.id);
    }
    return new Response("OK", { status: 200 });
  } catch (_) {
    return new Response("OK", { status: 200 });
  }
});
