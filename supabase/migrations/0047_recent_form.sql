-- Migration 0047: Add recent_form column to profiles
-- Populated by settle-predictions Edge Function after each settlement

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS recent_form TEXT DEFAULT '';

COMMENT ON COLUMN public.profiles.recent_form
  IS 'Last 10 prediction results newest-first: W=win, L=loss, D=draw. e.g. WWLDWLWWDL';
