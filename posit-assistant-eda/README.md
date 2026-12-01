# Exploring Aurora Lending with Posit Assistant

A Quarto document for stepping through exploratory analysis with Posit Assistant in Positron on Amazon SageMaker. It is the Posit Assistant demo from the Posit and AWS webinar "From 'No' to 'Go'" (November 2026).

The data is synthetic, and Aurora Lending Group is fictional.

## Files

- **`aurora-eda.qmd`:** the starting point. It has a setup cell and one prompt for each step: orient, load, check, analyze, follow up, and write a brief. Give each prompt to Posit Assistant and review the code it writes.
- **`aurora-eda-reference.qmd`:** worked code for each step, so you can compare results.
- **`athena.R`:** a small helper that queries Amazon Athena with paws. It needs no ODBC driver and no keys.

## Run it in Positron on Amazon SageMaker

1. Clone the repository in your Space's terminal:

   ```bash
   git clone https://github.com/blairj09/aws-webinar-november-2026.git
   ```

2. Open the `aws-webinar-november-2026` folder in Positron, the repository root, so that renv starts. Then install the pinned packages in the R console:

   ```r
   renv::restore()
   ```

3. Open `posit-assistant-eda/aurora-eda.qmd`, run the setup cell, and start with step 1.

The Space's execution role needs to query the `aurora_lending` database in Athena and to write query results to the `athena-query-results/` prefix of the demo bucket. Posit Assistant calls Claude on Amazon Bedrock with the same role.

## Use Athena powered by DuckDB (preview)

The `aurora-duckdb` workgroup in us-east-2 runs the same `aurora_lending` tables on Athena's DuckDB engine (preview, announced December 1, 2026). To use it, set this in the R console before you run the setup cell:

```r
Sys.setenv(POSIT_DEMO_WORKGROUP = "aurora-duckdb")
```

To go back to Athena engine version 3, set the variable to `primary`, or unset it.

Tested December 1, 2026, with `athena.R`: counts, joins, and group-bys return the same results as engine version 3, and so does a full read of `fct_loan_performance`. Know these differences:

- The SQL is the DuckDB dialect. Trino-only functions fail, for example `approx_percentile`. Use `quantile_cont` or `median`.
- `date_trunc()` returns a timestamp, not a date.
- On this small dataset, the queries are not faster. Do not claim a speed-up from this demo.
