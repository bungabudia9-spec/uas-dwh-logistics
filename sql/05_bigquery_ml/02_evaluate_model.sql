

SELECT *
FROM ML.ARIMA_EVALUATE(
  MODEL `uas-dwh-refa21.gold.monthly_load_forecast_model`,
  STRUCT(FALSE AS show_all_candidate_models)
);
