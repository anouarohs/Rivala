// supabase/functions/ia-analyst/index.ts
import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { requireAuth } from "../_shared/auth.ts"

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  // Handle CORS
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  if (req.method !== 'POST') {
    return new Response(
      JSON.stringify({ error: 'Method not allowed' }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 405,
      },
    )
  }

  try {
    await requireAuth(req)

    const { matchId, homeTeam, awayTeam, currentScore, minute } = await req.json()
    
    const groqApiKey = Deno.env.get('GROQ_API_KEY')
    if (!groqApiKey) {
      throw new Error('GROQ_API_KEY non configurée dans Supabase Vault')
    }

    const prompt = `Tu es un analyste tactique de football premium pour l'application Rivala.
Match: ${homeTeam} vs ${awayTeam}. 
Score actuel: ${currentScore}. 
Minute: ${minute}.

Donne une analyse tactique concise (2 phrases max) en français sur l'état actuel du match, les dynamiques probables et un conseil discret pour les pronostiqueurs. 
Ton: Professionnel, analytique, expert, un peu confidentiel.

Format de réponse attendu (JSON uniquement) :
{
  "insight": "...",
  "win_probability_home": 0.XX,
  "momentum": "home|away|balanced"
}`

    const groqResp = await fetch('https://api.groq.com/openai/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${groqApiKey}`,
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        model: 'llama-3.1-8b-instant',
        messages: [
          { role: 'system', content: 'Tu es un analyste tactique expert de football.' },
          { role: 'user', content: prompt }
        ],
        temperature: 0.7,
        max_tokens: 250,
        response_format: { type: 'json_object' }
      })
    })

    if (!groqResp.ok) {
      const error = await groqResp.text()
      throw new Error(`Erreur Groq: ${error}`)
    }

    const groqData = await groqResp.json()
    const content = JSON.parse(groqData.choices[0].message.content)

    return new Response(
      JSON.stringify(content),
      { 
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 200 
      }
    )

  } catch (error) {
    if (error instanceof Response) return error
    const message = error instanceof Error ? error.message : String(error)
    return new Response(
      JSON.stringify({ error: message }),
      { 
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 400 
      }
    )
  }
})
