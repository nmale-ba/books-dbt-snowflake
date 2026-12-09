-- Run once in a Snowsight SQL worksheet as ACCOUNTADMIN.
-- Creates: a small warehouse, a RAW database for source files, an ANALYTICS database for dbt output,
-- and a TRANSFORMER role that dbt uses.

use role accountadmin;

create warehouse if not exists DBT_WH
    warehouse_size = 'XSMALL'
    auto_suspend = 60
    auto_resume = true
    initially_suspended = true;

create database if not exists RAW;
create schema   if not exists RAW.BOOKS;
create database if not exists ANALYTICS;

create role if not exists TRANSFORMER;

grant usage on warehouse DBT_WH to role TRANSFORMER;

-- read access to raw data
grant usage  on database RAW                         to role TRANSFORMER;
grant usage  on schema   RAW.BOOKS                   to role TRANSFORMER;
grant select on all tables    in schema RAW.BOOKS    to role TRANSFORMER;
grant select on future tables in schema RAW.BOOKS    to role TRANSFORMER;

-- full control of the analytics database (dbt creates its own schemas here)
grant all on database ANALYTICS to role TRANSFORMER;

-- give the role to yourself (replace with your Snowflake username)
grant role TRANSFORMER to user <YOUR_SNOWFLAKE_USERNAME>;
