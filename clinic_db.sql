-- SQL Project - Data Cleaning

-- https://www.kaggle.com/datasets/swaptr/layoffs-2022






SELECT * 
FROM world_layoffs.layoffs;



-- first thing we want to do is create a staging table. This is the one we will work in and clean the data. We want a table with the raw data in case something happens
CREATE TABLE world_layoffs.layoffs_staging 
LIKE world_layoffs.layoffs;

INSERT layoffs_staging 
SELECT * FROM world_layoffs.layoffs;


-- now when we are data cleaning we usually follow a few steps
-- 1. check for duplicates and remove any
-- 2. standardize data and fix errors
-- 3. Look at null values and see what 
-- 4. remove any columns and rows that are not necessary - few ways



-- 1. Remove Duplicates

# First let's check for duplicates



SELECT *
FROM world_layoffs.layoffs_staging
;

SELECT company, industry, total_laid_off,`date`,
		ROW_NUMBER() OVER (
			PARTITION BY company, industry, total_laid_off,`date`) AS row_num
	FROM 
		world_layoffs.layoffs_staging;



SELECT *
FROM (
	SELECT company, industry, total_laid_off,`date`,
		ROW_NUMBER() OVER (
			PARTITION BY company, industry, total_laid_off,`date`
			) AS row_num
	FROM 
		world_layoffs.layoffs_staging
) duplicates
WHERE 
	row_num > 1;
    
-- let's just look at oda to confirm
SELECT *
FROM world_layoffs.layoffs_staging
WHERE company = 'Oda'
;
-- it looks like these are all legitimate entries and shouldn't be deleted. We need to really look at every single row to be accurate

-- these are our real duplicates 
SELECT *
FROM (
	SELECT company, location, industry, total_laid_off,percentage_laid_off,`date`, stage, country, funds_raised_millions,
		ROW_NUMBER() OVER (
			PARTITION BY company, location, industry, total_laid_off,percentage_laid_off,`date`, stage, country, funds_raised_millions
			) AS row_num
	FROM 
		world_layoffs.layoffs_staging
) duplicates
WHERE 
	row_num > 1;

-- these are the ones we want to delete where the row number is > 1 or 2or greater essentially

-- now you may want to write it like this:
WITH DELETE_CTE AS 
(
SELECT *
FROM (
	SELECT company, location, industry, total_laid_off,percentage_laid_off,`date`, stage, country, funds_raised_millions,
		ROW_NUMBER() OVER (
			PARTITION BY company, location, industry, total_laid_off,percentage_laid_off,`date`, stage, country, funds_raised_millions
			) AS row_num
	FROM 
		world_layoffs.layoffs_staging
) duplicates
WHERE 
	row_num > 1
)
DELETE
FROM DELETE_CTE
;


WITH DELETE_CTE AS (
	SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions, 
    ROW_NUMBER() OVER (PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) AS row_num
	FROM world_layoffs.layoffs_staging
)
DELETE FROM world_layoffs.layoffs_staging
WHERE (company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions, row_num) IN (
	SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions, row_num
	FROM DELETE_CTE
) AND row_num > 1;

-- one solution, which I think is a good one. Is to create a new column and add those row numbers in. Then delete where row numbers are over 2, then delete that column
-- so let's do it!!

ALTER TABLE world_layoffs.layoffs_staging ADD row_num INT;


SELECT *
FROM world_layoffs.layoffs_staging
;

CREATE TABLE `world_layoffs`.`layoffs_staging2` (
`company` text,
`location`text,
`industry`text,
`total_laid_off` INT,
`percentage_laid_off` text,
`date` text,
`stage`text,
`country` text,
`funds_raised_millions` int,
row_num INT
);

INSERT INTO `world_layoffs`.`layoffs_staging2`
(`company`,
`location`,
`industry`,
`total_laid_off`,
`percentage_laid_off`,
`date`,
`stage`,
`country`,
`funds_raised_millions`,
`row_num`)
SELECT `company`,
`location`,
`industry`,
`total_laid_off`,
`percentage_laid_off`,
`date`,
`stage`,
`country`,
`funds_raised_millions`,
		ROW_NUMBER() OVER (
			PARTITION BY company, location, industry, total_laid_off,percentage_laid_off,`date`, stage, country, funds_raised_millions
			) AS row_num
	FROM 
		world_layoffs.layoffs_staging;

-- now that we have this we can delete rows were row_num is greater than 2

DELETE FROM world_layoffs.layoffs_staging2
WHERE row_num >= 2;







-- 2. Standardize Data

SELECT * 
FROM world_layoffs.layoffs_staging2;

-- if we look at industry it looks like we have some null and empty rows, let's take a look at these
SELECT DISTINCT industry
FROM world_layoffs.layoffs_staging2
ORDER BY industry;

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL 
OR industry = ''
ORDER BY industry;

-- let's take a look at these
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE company LIKE 'Bally%';
-- nothing wrong here
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE company LIKE 'airbnb%';

-- it looks like airbnb is a travel, but this one just isn't populated.
-- I'm sure it's the same for the others. What we can do is
-- write a query that if there is another row with the same company name, it will update it to the non-null industry values
-- makes it easy so if there were thousands we wouldn't have to manually check them all

-- we should set the blanks to nulls since those are typically easier to work with
UPDATE world_layoffs.layoffs_staging2
SET industry = NULL
WHERE industry = '';

-- now if we check those are all null

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL 
OR industry = ''
ORDER BY industry;

-- now we need to populate those nulls if possible

UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;

-- and if we check it looks like Bally's was the only one without a populated row to populate this null values
SELECT *
FROM world_layoffs.layoffs_staging2
WHERE industry IS NULL 
OR industry = ''
ORDER BY industry;

-- ---------------------------------------------------

-- I also noticed the Crypto has multiple different variations. We need to standardize that - let's say all to Crypto
SELECT DISTINCT industry
FROM world_layoffs.layoffs_staging2
ORDER BY industry;

UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry IN ('Crypto Currency', 'CryptoCurrency');

-- now that's taken care of:
SELECT DISTINCT industry
FROM world_layoffs.layoffs_staging2
ORDER BY industry;

-- --------------------------------------------------
-- we also need to look at 

SELECT *
FROM world_layoffs.layoffs_staging2;

-- everything looks good except apparently we have some "United States" and some "United States." with a period at the end. Let's standardize this.
SELECT DISTINCT country
FROM world_layoffs.layoffs_staging2
ORDER BY country;

UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country);

-- now if we run this again it is fixed
SELECT DISTINCT country
FROM world_layoffs.layoffs_staging2
ORDER BY country;


-- Let's also fix the date columns:
SELECT *
FROM world_layoffs.layoffs_staging2;

-- we can use str to date to update this field
UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

-- now we can convert the data type properly
ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;


SELECT *
FROM world_layoffs.layoffs_staging2;





-- 3. Look at Null Values

-- the null values in total_laid_off, percentage_laid_off, and funds_raised_millions all look normal. I don't think I want to change that
-- I like having them null because it makes it easier for calculations during the EDA phase

-- so there isn't anything I want to change with the null values




-- 4. remove any columns and rows we need to

SELECT *
FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL;


SELECT *
FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

-- Delete Useless data we can't really use
DELETE FROM world_layoffs.layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

SELECT * 
FROM world_layoffs.layoffs_staging2;

ALTER TABLE layoffs_staging2
DROP COLUMN row_num;


SELECT * 
FROM world_layoffs.layoffs_staging2;















-- HEALTHCARE SQL PROJECT
-- Run in MySQL / MariaDB / compatible. Minor DATE functions may vary in other engines.

DROP DATABASE IF EXISTS clinic_db;
CREATE DATABASE clinic_db;
USE clinic_db;

-- Patients
CREATE TABLE patients (
  patient_id INT PRIMARY KEY,
  first_name VARCHAR(50),
  last_name VARCHAR(50),
  gender VARCHAR(10),
  birth_date DATE,
  city VARCHAR(50)
);

-- Providers (doctors)
CREATE TABLE providers (
  provider_id INT PRIMARY KEY,
  name VARCHAR(100),
  specialty VARCHAR(50)
);

-- Appointments
CREATE TABLE appointments (
  appointment_id INT PRIMARY KEY,
  patient_id INT,
  provider_id INT,
  scheduled_date DATE,
  scheduled_time TIME,
  status VARCHAR(20), -- 'attended','no-show','cancelled'
  created_at DATETIME,
  FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
  FOREIGN KEY (provider_id) REFERENCES providers(provider_id)
);

-- Visits (actual visit records with diagnosis & treatment)
CREATE TABLE visits (
  visit_id INT PRIMARY KEY,
  appointment_id INT,
  diagnosis VARCHAR(255),
  treatment VARCHAR(255),
  outcome VARCHAR(50), -- 'recovered','improving','unchanged','worse'
  visit_date DATE,
  visit_time TIME,
  FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
);

-- Billing (simple)
CREATE TABLE billing (
  bill_id INT PRIMARY KEY,
  visit_id INT,
  amount DECIMAL(10,2),
  paid BOOLEAN,
  paid_date DATE,
  FOREIGN KEY (visit_id) REFERENCES visits(visit_id)
);

-- SAMPLE DATA: Patients
INSERT INTO patients VALUES
(1,'David','Okoro','Male','1992-03-10','Enugu'),
(2,'Chinwe','Eze','Female','1985-07-22','Lagos'),
(3,'Aisha','Abubakar','Female','2001-11-05','Kano'),
(4,'Emeka','Nwafor','Male','1978-01-17','Abuja'),
(5,'Fatima','Ibrahim','Female','1998-05-30','Kaduna'),
(6,'Paul','Nwosu','Male','2010-09-12','Enugu'); -- child

-- SAMPLE DATA: Providers
INSERT INTO providers VALUES
(1,'Dr. Adaobi Okafor','General Practice'),
(2,'Dr. Michael Peters','Pediatrics'),
(3,'Dr. Grace Mensah','Internal Medicine');

-- SAMPLE DATA: Appointments
INSERT INTO appointments VALUES
(1001,1,1,'2025-10-01','09:00:00','attended','2025-09-20 10:00:00'),
(1002,2,1,'2025-10-01','09:30:00','no-show','2025-09-20 11:00:00'),
(1003,3,2,'2025-10-02','10:00:00','attended','2025-09-21 09:15:00'),
(1004,4,3,'2025-10-03','11:00:00','cancelled','2025-09-22 14:05:00'),
(1005,5,1,'2025-10-03','11:30:00','attended','2025-09-23 08:22:00'),
(1006,6,2,'2025-10-04','08:30:00','attended','2025-09-24 12:00:00'),
(1007,1,3,'2025-10-06','15:00:00','no-show','2025-09-25 10:00:00'),
(1008,2,1,'2025-10-07','09:00:00','attended','2025-09-26 09:00:00'),
(1009,3,2,'2025-10-07','09:45:00','attended','2025-09-26 09:15:00'),
(1010,4,3,'2025-10-08','10:30:00','attended','2025-09-27 10:00:00');

-- SAMPLE DATA: Visits (only for attended)
INSERT INTO visits VALUES
(5001,1001,'Upper Respiratory Infection','Antibiotics & Rest','recovered','2025-10-01','09:20:00'),
(5002,1003,'Malaria','Antimalarial Course','recovered','2025-10-02','10:15:00'),
(5003,1005,'Gastritis','PPI & Diet Advice','improving','2025-10-03','11:45:00'),
(5004,1006,'Routine Pediatric Check','Vaccination','recovered','2025-10-04','08:40:00'),
(5005,1008,'Hypertension','Lifestyle + Medication','improving','2025-10-07','09:10:00'),
(5006,1009,'Ear Infection','Antibiotics','recovered','2025-10-07','09:55:00'),
(5007,1010,'Type 2 Diabetes','Medication Adjustment','unchanged','2025-10-08','10:45:00');

-- SAMPLE DATA: Billing
INSERT INTO billing VALUES
(9001,5001,30.00,TRUE,'2025-10-01'),
(9002,5002,45.00,TRUE,'2025-10-02'),
(9003,5003,25.00,FALSE,NULL),
(9004,5004,20.00,TRUE,'2025-10-04'),
(9005,5005,50.00,TRUE,'2025-10-07'),
(9006,5006,35.00,TRUE,'2025-10-07'),
(9007,5007,40.00,FALSE,NULL);


















