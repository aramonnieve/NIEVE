-- Immutable, provider-native forecast persistence for MET Norway Locationforecast 2.0.
-- This remains separate from piste predictions and from station observations.
CREATE TABLE IF NOT EXISTS provider_forecast_run (
    id bigserial PRIMARY KEY,
    source_id text NOT NULL,
    resort_id text NOT NULL REFERENCES resort(id),
    model_id text NOT NULL,
    model_family text NOT NULL,
    dependence_group text NOT NULL,
    run_issued_at timestamptz NOT NULL,
    retrieved_at timestamptz NOT NULL,
    source_url text NOT NULL,
    raw_sha256 char(64) NOT NULL CHECK (raw_sha256 ~ '^[0-9a-f]{64}$'),
    raw_bytes bigint NOT NULL CHECK (raw_bytes > 0),
    license_status text NOT NULL,
    attribution text NOT NULL,
    temporal_resolution text NOT NULL,
    model_grid_resolution_km double precision CHECK (
        model_grid_resolution_km IS NULL OR model_grid_resolution_km > 0
    ),
    latitude double precision NOT NULL CHECK (latitude BETWEEN -90 AND 90),
    longitude double precision NOT NULL CHECK (longitude BETWEEN -180 AND 180),
    elevation_m double precision,
    forecast_horizon text NOT NULL,
    UNIQUE (source_id, resort_id, model_id, run_issued_at, raw_sha256)
);
CREATE TABLE IF NOT EXISTS provider_forecast_value (
    id bigserial PRIMARY KEY,
    run_id bigint NOT NULL REFERENCES provider_forecast_run(id) ON DELETE CASCADE,
    source_record_id text NOT NULL,
    valid_at timestamptz NOT NULL,
    parameter text NOT NULL,
    value double precision NOT NULL,
    units text NOT NULL,
    interval_start_at timestamptz NOT NULL,
    interval_end_at timestamptz NOT NULL,
    interval_hours double precision NOT NULL CHECK (interval_hours >= 0),
    spatial_support text NOT NULL,
    level_type text NOT NULL,
    CHECK (interval_end_at >= interval_start_at),
    UNIQUE (run_id, source_record_id)
);
CREATE INDEX IF NOT EXISTS provider_forecast_run_resort_cycle_idx
    ON provider_forecast_run (resort_id, run_issued_at DESC);
CREATE INDEX IF NOT EXISTS provider_forecast_value_valid_idx
    ON provider_forecast_value (parameter, valid_at);
CREATE INDEX IF NOT EXISTS provider_forecast_value_run_idx
    ON provider_forecast_value (run_id, parameter, valid_at);
