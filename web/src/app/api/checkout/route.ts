import { createRouteHandlerClient } from '@supabase/auth-helpers-nextjs';
import { cookies } from 'next/headers';
import { NextResponse } from 'next/server';
import Stripe from 'stripe';

const stripe = new Stripe(process.env.STRIPE_SECRET_KEY!, {
  apiVersion: '2022-11-15' as any,
});

export async function POST(req: Request) {
  try {
    const supabase = createRouteHandlerClient({ cookies });
    const { data: { session: authSession } } = await supabase.auth.getSession();

    if (!authSession) {
      return new NextResponse('Unauthorized', { status: 401 });
    }

    const { slotId, duration, creative } = await req.json();

    // 1. Fetch slot details for pricing
    const { data: slot, error: slotError } = await supabase
      .from('stand_slots')
      .select('*')
      .eq('id', slotId)
      .single();

    if (slotError || !slot) {
      return new NextResponse('Slot not found', { status: 404 });
    }

    // 2. Determine price and duration days
    let amount = 0;
    let durationDays = 1;
    if (duration === '24h') {
      amount = slot.price_24h_usd;
      durationDays = 1;
    } else if (duration === '7d') {
      amount = slot.price_7d_usd;
      durationDays = 7;
    } else if (duration === '30d') {
      amount = slot.price_30d_usd;
      durationDays = 30;
    }

    if (!amount) {
      return new NextResponse('Invalid duration', { status: 400 });
    }

    // 3. Create a pending booking in Supabase to get an ID
    const { data: booking, error: bookingError } = await supabase
      .from('stand_bookings')
      .insert({
        slot_id: slotId,
        tipster_user_id: authSession.user.id,
        status: 'pending',
        creative: creative,
        starts_at: new Date().toISOString(), // Temporary, will be updated by webhook
        ends_at: new Date(Date.now() + 86400000).toISOString(), // Temporary
      })
      .select()
      .single();

    if (bookingError) {
      console.error('Booking error:', bookingError);
      return new NextResponse('Internal error', { status: 500 });
    }

    // 4. Create Stripe Checkout Session
    const checkoutSession = await stripe.checkout.sessions.create({
      payment_method_types: ['card'],
      line_items: [
        {
          price_data: {
            currency: 'usd',
            product_data: {
              name: `Rivala Stand: ${slot.description_fr}`,
              description: `Durée : ${duration}`,
            },
            unit_amount: Math.round(amount * 100),
          },
          quantity: 1,
        },
      ],
      mode: 'payment',
      success_url: `${req.headers.get('origin')}/boost?success=true&booking_id=${booking.id}`,
      cancel_url: `${req.headers.get('origin')}/boost?canceled=true`,
      metadata: {
        booking_id: booking.id,
        duration_days: durationDays.toString(),
      },
    });

    return NextResponse.json({ url: checkoutSession.url });
  } catch (err: any) {
    console.error('Checkout error:', err);
    return new NextResponse(err.message, { status: 500 });
  }
}
