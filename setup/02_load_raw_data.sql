-- Run in Snowsight after 01_snowflake_setup.sql.
-- Part A creates a stage and file format. Then upload the 10 CSVs to the stage in the UI.
-- Part B creates one table per year and copies each file in.

use role accountadmin;
use warehouse DBT_WH;
use schema RAW.BOOKS;

---------------------------------------------------------------- Part A
create or replace file format CSV_BOOKS
    type = csv
    skip_header = 1
    field_optionally_enclosed_by = '"'
    empty_field_as_null = true
    null_if = ('')
    encoding = 'UTF8';

create or replace stage BOOKS_STAGE
    file_format = CSV_BOOKS;

-- >>> Now upload the 10 CSV files to RAW.BOOKS.BOOKS_STAGE in the Snowsight UI. <<<
-- Check they arrived (expect 10 files):
list @BOOKS_STAGE;

---------------------------------------------------------------- Part B
create or replace table FINAL_BOOKS_DATASET_2014 (
    ISBN             varchar,
    SALES_YEAR       integer,
    POSITION         integer,
    TITLE            varchar,
    AUTHOR           varchar,
    IMPRINT          varchar,
    PUBLISHER_GROUP  varchar,
    VOLUME           integer,
    VALUE            float,
    RRP              float,
    ASP              float,
    BINDING          varchar,
    PUBL_DATE        varchar,
    PRODUCT_CLASS    varchar,
    GR_TITLE         varchar,
    GR_AUTHOR        varchar,
    GR_RATING        float,
    GR_PAGES         float,
    GB_TITLE         varchar,
    GB_AUTHOR        varchar,
    GB_DESC          varchar,
    GB_PAGES         float,
    GB_GENRE         varchar
);

-- same structure for the other nine years
create or replace table FINAL_BOOKS_DATASET_2015 like FINAL_BOOKS_DATASET_2014;
create or replace table FINAL_BOOKS_DATASET_2016 like FINAL_BOOKS_DATASET_2014;
create or replace table FINAL_BOOKS_DATASET_2017 like FINAL_BOOKS_DATASET_2014;
create or replace table FINAL_BOOKS_DATASET_2018 like FINAL_BOOKS_DATASET_2014;
create or replace table FINAL_BOOKS_DATASET_2019 like FINAL_BOOKS_DATASET_2014;
create or replace table FINAL_BOOKS_DATASET_2020 like FINAL_BOOKS_DATASET_2014;
create or replace table FINAL_BOOKS_DATASET_2021 like FINAL_BOOKS_DATASET_2014;
create or replace table FINAL_BOOKS_DATASET_2022 like FINAL_BOOKS_DATASET_2014;
create or replace table FINAL_BOOKS_DATASET_2023 like FINAL_BOOKS_DATASET_2014;

-- load each file into its year's table
copy into FINAL_BOOKS_DATASET_2014 from @BOOKS_STAGE pattern = '.*_2014\\.csv.*';
copy into FINAL_BOOKS_DATASET_2015 from @BOOKS_STAGE pattern = '.*_2015\\.csv.*';
copy into FINAL_BOOKS_DATASET_2016 from @BOOKS_STAGE pattern = '.*_2016\\.csv.*';
copy into FINAL_BOOKS_DATASET_2017 from @BOOKS_STAGE pattern = '.*_2017\\.csv.*';
copy into FINAL_BOOKS_DATASET_2018 from @BOOKS_STAGE pattern = '.*_2018\\.csv.*';
copy into FINAL_BOOKS_DATASET_2019 from @BOOKS_STAGE pattern = '.*_2019\\.csv.*';
copy into FINAL_BOOKS_DATASET_2020 from @BOOKS_STAGE pattern = '.*_2020\\.csv.*';
copy into FINAL_BOOKS_DATASET_2021 from @BOOKS_STAGE pattern = '.*_2021\\.csv.*';
copy into FINAL_BOOKS_DATASET_2022 from @BOOKS_STAGE pattern = '.*_2022\\.csv.*';
copy into FINAL_BOOKS_DATASET_2023 from @BOOKS_STAGE pattern = '.*_2023\\.csv.*';

-- check: every year should show 5000 rows
select 2014 as yr, count(*) from FINAL_BOOKS_DATASET_2014 union all
select 2015, count(*) from FINAL_BOOKS_DATASET_2015 union all
select 2016, count(*) from FINAL_BOOKS_DATASET_2016 union all
select 2017, count(*) from FINAL_BOOKS_DATASET_2017 union all
select 2018, count(*) from FINAL_BOOKS_DATASET_2018 union all
select 2019, count(*) from FINAL_BOOKS_DATASET_2019 union all
select 2020, count(*) from FINAL_BOOKS_DATASET_2020 union all
select 2021, count(*) from FINAL_BOOKS_DATASET_2021 union all
select 2022, count(*) from FINAL_BOOKS_DATASET_2022 union all
select 2023, count(*) from FINAL_BOOKS_DATASET_2023;

-- dbt's role needs read access to these new tables (covered by the FUTURE grant, but safe to repeat)
grant select on all tables in schema RAW.BOOKS to role TRANSFORMER;
