# Website Clickstream Analysis using Apache Pig

A Big Data Analytics mini-project demonstrating clickstream log analysis with Apache Pig (Pig Latin) on Hadoop/HDFS.

## Project contents

- `clickstream_analysis.pig` — Pig Latin analysis script.
- `data/clickstream.csv` — synthetic demonstration dataset with 2,000 request rows.
- `scripts/generate_charts.py` — creates charts from the CSV dataset using Matplotlib.
- `report.pdf` — original mini-project report supplied with the project.
- `output/` — destination for Pig output files.
- `screenshots/` — place execution screenshots here.

## Dataset note

The supplied PDF describes a 2,000-row dataset and reports aggregate results, but it does not include the original CSV file. Therefore, `data/clickstream.csv` is a **synthetic demonstration dataset**, generated to reflect the report's key stated totals (including page counts, HTTP status counts, browser counts, referrer counts, and peak-hour count). It is not the original dataset used to produce the report. Some fields, such as individual timestamps, user-to-request mapping, and byte counts, are generated sample values.

## Requirements

- Java (compatible with your Hadoop installation)
- Apache Hadoop (HDFS, YARN)
- Apache Pig
- Python 3 (only for charts)
- Matplotlib (only for charts)

Install Python dependency:

```bash
python -m pip install -r requirements.txt
```

## Run the Pig analysis

Start Hadoop services (commands may differ by installation):

```bash
start-dfs.sh
start-yarn.sh
```

Create the HDFS input directory and upload the CSV:

```bash
hdfs dfs -mkdir -p /user/hadoop/clickstream
hdfs dfs -put -f data/clickstream.csv /user/hadoop/clickstream/clickstream.csv
```

Run Pig from the project root:

```bash
pig clickstream_analysis.pig
```

The script writes result directories under the HDFS working directory named `output/`:
`page_visits`, `status_counts`, `error_counts`, `browser_share`, `traffic_sources`, `total_bytes`, and `hourly_traffic`.

Read an example result:

```bash
hdfs dfs -cat output/page_visits/part-r-00000
```

If an output directory already exists, remove it before rerunning:

```bash
hdfs dfs -rm -r output
```

## Generate charts

```bash
python scripts/generate_charts.py
```

Charts are saved under `output/charts/`.

## Main analyses

1. Most visited pages.
2. HTTP status-code distribution and error counts.
3. Browser share.
4. Traffic sources.
5. Total bytes transferred.
6. Hourly website traffic.

## Important

The Pig script expects the input path `/user/hadoop/clickstream/clickstream.csv` in HDFS. Change that path if your HDFS username or folder is different.
