Create database SNPBIPR
CREATE OR REPLACE STORAGE INTEGRATION PBI_INTEGRATION
TYPE = EXTERNAL_STAGE
STORAGE_PROVIDER ='S3'
ENABLED = TRUE  
STORAGE_AWS_ROLE_ARN= 'arn:aws:iam::993666109358:role/BIteam'
STORAGE_ALLOWED_LOCATIONS=('S3://snpbipr1/')
COMMENT = 'OPTIONAL COMMENT'

--Description Integration Object--
desc integration PBI_INTEGRATION;
---ingesting the data from AWS s3 to Snowflakes---
CREATE SCHEMA PBI_DATA;
CREATE TABLE  PBI_DATASET
(Year int,
Location string,
Area int,
Rainfall float,
Temperature float,
Soil_type string,
Irrigation string,
yeilds int,
Humidity float,
Crops string,
price int,
Season string
);

SELECT * FROM PBI_DATASET

---Create stage for PBI dataset--
CREATE STAGE SNPBIPR.PBI_DATA.PBI_STAGE
url = 'S3://snpbipr1/'
STORAGE_INTEGRATION = PBI_INTEGRATION

--Adding the data into table which been created--
copy into PBI_DATASET
from @PBI_STAGE
file_format = (type=csv field_delimiter=',' skip_header=1 )
on_error = 'continue'
list @PBI_STAGE

select * from PBI_DATASET
--Data transformations--
--Copying the data to another table to perform transformations on table---
CREATE TABLE AGGRICULTURE as 
SELECT * FROM PBI_DATASET;
SELECT * FROM AGGRICULTURE;
--Transformations updating rainfall and area---
UPDATE AGGRICULTURE
set RAINFALL = 1.1*RAINFALL;
UPDATE AGGRICULTURE
set area = 0.9*Area;
--ADDING COLUMNS--
--Year 2004 -2009 = Y1--
--Year 2010 -2015 = Y2--
--Year 2016 -2019 = Y3--
ALTER Table AGGRICULTURE
add YEAR_GROUP string;
SELECT * FROM AGGRICULTURE
UPDATE AGGRICULTURE
SET YEAR_GROUP = 
    CASE
        WHEN YEAR BETWEEN 2004 AND 2009 THEN 'Y1'
        WHEN YEAR BETWEEN 2010 AND 2015 THEN 'Y2'
        WHEN YEAR BETWEEN 2016 AND 2019 THEN 'Y3'
    END;

--Rainfall Groups--
ALTER Table AGGRICULTURE
add Rainfall_group string;
UPDATE AGGRICULTURE
SET Rainfall_group = 
    CASE
        WHEN RAINFALL BETWEEN 255 AND 1200 THEN 'LOW'
        WHEN RAINFALL  BETWEEN 1200 AND 2800 THEN 'MEDIUM'
        WHEN RAINFALL BETWEEN 2800 AND 4103 THEN 'HIGH'
    END;

    SHOW WAREHOUSES;
