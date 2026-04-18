// @ts-ignore: Deno remote import
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
// @ts-ignore: Deno remote import
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
// @ts-ignore: Deno remote import
import Stripe from 'https://esm.sh/stripe@12.0.0?target=deno'
import { handleCors } from '../_shared/cors.ts'

// @ts-ignore: Deno is global in Supabase
const stripe = new Stripe(Deno.env.get('STRIPE_SECRET_KEY') ?? '', {
  apiVersion: '2022-11-15',
  httpClient: Stripe.createFetchHttpClient(),
})

// @ts-ignore: Deno is global in Supabase
const endpointSecret = Deno.env.get('STRIPE_WEBHOOK_SECRET') ?? ''

// @ts-ignore: Deno is global in Supabase
serve(async (req) => {
  if (req.method === 'OPTIONS') return handleCors(req)

  const signature = req.headers.get('stripe-signature')
  if (!signature) {
    return new Response('No signature', { status: 400 })
  }

  try {
    const body = await req.text()
    const event = stripe.webhooks.constructEvent(body, signature, endpointSecret)

    if (event.type === 'checkout.session.completed') {
      const session = event.data.object as Stripe.Checkout.Session
      const metadata = session.metadata
      const bookingId = metadata?.booking_id

      if (bookingId) {
        const supabase = createClient(
          // @ts-ignore: Deno is global in Supabase
          Deno.env.get('SUPABASE_URL') ?? '',
          // @ts-ignore: Deno is global in Supabase
          Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
        )

        // Find duration from metadata or defaults
        const durationDays = parseInt(metadata?.duration_days ?? '1')
        
        const now = new Date()
        const endsAt = new Date()
        endsAt.setDate(now.getDate() + durationDays)

        const { error } = await supabase
          .from('stand_bookings')
          .update({
            status: 'active',
            starts_at: now.toISOString(),
            ends_at: endsAt.toISOString(),
            payment_ref: session.id,
          })
          .eq('id', bookingId)

        if (error) {
          console.error('Error updating booking:', error)
          return new Response('Error updating booking', { status: 500 })
        }

        console.log(`Booking ${bookingId} activated until ${endsAt.toISOString()}`)
      }
    }

    return new Response(JSON.stringify({ received: true }), {
      status: 200,
      headers: { 'Content-Type': 'application/json' },
    })
  } catch (err) {
    const error = err instanceof Error ? err : new Error(String(err))
    console.error('Webhook Error:', error.message)
    return new Response(`Webhook Error: ${error.message}`, { status: 400 })
  }
})
