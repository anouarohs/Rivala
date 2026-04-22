-- Migration 0048: Targeted performance indexes
-- Only add indexes that are still missing after 0006, 0008, 0009, and 0039.

-- Predictions: user history filtered by status.
CREATE INDEX IF NOT EXISTS idx_predictions_user_status_created
  ON public.predictions(user_id, status, created_at DESC);

-- Stand analytics: tipster dashboards usually drill into one booking over time.
CREATE INDEX IF NOT EXISTS idx_stand_impressions_booking_created
  ON public.stand_impressions(booking_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_stand_clicks_booking_created
  ON public.stand_clicks(booking_id, created_at DESC);

-- Chat rich messages: shared_prediction/shared_trade lookups in metadata.
CREATE INDEX IF NOT EXISTS idx_chat_messages_metadata_gin
  ON public.chat_messages USING gin(metadata);
