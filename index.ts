// Edge Function "sync": mengambil gempa terbaru dari BMKG dan menyimpannya.
// Hanya mengurus gempa BMKG.
import { createClient } from 'jsr:@supabase/supabase-js@2'

const sb = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!)

async function quake() {
  const r = await fetch('https://data.bmkg.go.id/DataMKG/TEWS/autogempa.json')
  if (!r.ok) throw new Error('BMKG ' + r.status)
  const g = (await r.json()).Infogempa.gempa
  const { error } = await sb.from('earthquakes').upsert({
    event_time: g.DateTime, magnitude: Number(g.Magnitude), depth: g.Kedalaman,
    region: g.Wilayah, potential: g.Potensi ?? null, felt: g.Dirasakan ?? null,
    coordinates: g.Coordinates, tanggal: g.Tanggal, jam: g.Jam,
  }, { onConflict: 'event_time', ignoreDuplicates: true })
  if (error) throw error
  return 'gempa ' + g.DateTime
}

Deno.serve(async (req) => {
  if (new URL(req.url).searchParams.get('job') !== 'quake') return new Response('job tidak dikenal', { status: 400 })
  try {
    return new Response('ok: ' + await quake())
  } catch (e) {
    return new Response('gagal: ' + (e as Error).message, { status: 500 })
  }
})
