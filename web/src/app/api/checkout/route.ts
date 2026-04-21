import { createRouteHandlerClient } from "@supabase/auth-helpers-nextjs";
import { cookies } from "next/headers";
import { NextResponse } from "next/server";
import Stripe from "stripe";

export const dynamic = "force-dynamic";

function getStripeClient() {
  const secretKey = process.env.STRIPE_SECRET_KEY;

  if (!secretKey) {
    throw new Error("Missing STRIPE_SECRET_KEY");
  }

  return new Stripe(secretKey);
}

const ALLOWED_SOCIAL_HOSTS = [
  "t.me",
  "telegram.me",
  "x.com",
  "twitter.com",
  "wa.me",
  "whatsapp.com",
  "chat.whatsapp.com",
  "instagram.com",
];

function isAllowedSocialUrl(value?: string) {
  if (!value?.trim()) return true;

  try {
    const url = new URL(value);
    const host = url.hostname.toLowerCase().replace(/^www\./, "");

    return ALLOWED_SOCIAL_HOSTS.some(
      (allowedHost) => host === allowedHost || host.endsWith(`.${allowedHost}`),
    );
  } catch {
    return false;
  }
}

export async function POST(req: Request) {
  try {
    const stripe = getStripeClient();
    const supabase = createRouteHandlerClient({ cookies });
    const {
      data: { session: authSession },
    } = await supabase.auth.getSession();

    if (!authSession) {
      return new NextResponse("Unauthorized", { status: 401 });
    }

    const { slotId, duration, creative } = await req.json();

    if (!isAllowedSocialUrl(creative?.cta_url)) {
      return new NextResponse(
        "Only Telegram, X, WhatsApp, and Instagram links are allowed for tipster stands.",
        { status: 400 },
      );
    }

    const { data: slot, error: slotError } = await supabase
      .from("stand_slots")
      .select("*")
      .eq("id", slotId)
      .single();

    if (slotError || !slot) {
      return new NextResponse("Slot not found", { status: 404 });
    }

    let amount = 0;
    let durationDays = 1;

    if (duration === "24h") {
      amount = slot.price_24h_usd;
      durationDays = 1;
    } else if (duration === "7d") {
      amount = slot.price_7d_usd;
      durationDays = 7;
    } else if (duration === "30d") {
      amount = slot.price_30d_usd;
      durationDays = 30;
    }

    if (!amount) {
      return new NextResponse("Invalid duration", { status: 400 });
    }

    const { data: booking, error: bookingError } = await supabase
      .from("stand_bookings")
      .insert({
        slot_id: slotId,
        tipster_user_id: authSession.user.id,
        status: "pending",
        creative,
        starts_at: new Date().toISOString(),
        ends_at: new Date(Date.now() + 86400000).toISOString(),
      })
      .select()
      .single();

    if (bookingError) {
      console.error("Booking error:", bookingError);
      return new NextResponse("Internal error", { status: 500 });
    }

    const checkoutSession = await stripe.checkout.sessions.create({
      payment_method_types: ["card"],
      line_items: [
        {
          price_data: {
            currency: "usd",
            product_data: {
              name: `Rivala Stand: ${slot.description_fr}`,
              description: `Duree : ${duration}`,
            },
            unit_amount: Math.round(amount * 100),
          },
          quantity: 1,
        },
      ],
      mode: "payment",
      success_url: `${req.headers.get("origin")}/boost?success=true&booking_id=${booking.id}`,
      cancel_url: `${req.headers.get("origin")}/boost?canceled=true`,
      metadata: {
        booking_id: booking.id,
        duration_days: durationDays.toString(),
      },
    });

    return NextResponse.json({ url: checkoutSession.url });
  } catch (err) {
    console.error("Checkout error:", err);
    const message =
      err instanceof Error ? err.message : "Unknown checkout error";
    return new NextResponse(message, { status: 500 });
  }
}
