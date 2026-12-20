USE Pune_Career_Intelligence;

CREATE TABLE Companies (
    Company_ID INT AUTO_INCREMENT PRIMARY KEY,
    Company_Name VARCHAR(150) UNIQUE
);

CREATE TABLE Jobs (
    Job_ID VARCHAR(20) PRIMARY KEY,
    Company_ID INT,
    Job_Title VARCHAR(100),
    Job_Category VARCHAR(100),
    Location VARCHAR(100),
    Experience_Min INT,
    Experience_Max INT,
    Salary_Min DECIMAL(12,2),
    Salary_Max DECIMAL(12,2),
    Average_Salary DECIMAL(12,2),
    Experience_Category VARCHAR(50),
    Employment_Type VARCHAR(50),
    Posted_Date DATE,
    Source VARCHAR(100),
    Source_URL TEXT,
    Collected_Date DATE,
    Data_Type VARCHAR(100),

    FOREIGN KEY (Company_ID)
    REFERENCES Companies(Company_ID)
);

CREATE TABLE Job_Skills (
    Job_ID VARCHAR(20),
    Skill_Name VARCHAR(100),

    PRIMARY KEY (Job_ID, Skill_Name),

    FOREIGN KEY (Job_ID)
    REFERENCES Jobs(Job_ID)
);


CREATE TABLE staging_jobs (
    Job_ID VARCHAR(20),
    Company VARCHAR(150),
    Job_Title VARCHAR(100),
    Job_Category VARCHAR(100),
    Location VARCHAR(100),
    Experience_Min INT,
    Experience_Max INT,
    Salary_Min DECIMAL(12,2),
    Salary_Max DECIMAL(12,2),
    Employment_Type VARCHAR(50),
    Skills TEXT,
    Posted_Date DATE,
    Source VARCHAR(100),
    Source_URL TEXT,
    Collected_Date DATE,
    Data_Type VARCHAR(100),
    Average_Salary DECIMAL(12,2),
    Experience_Category VARCHAR(50)
);

CREATE TABLE staging_job_skills (
    Job_ID VARCHAR(20),
    Skills VARCHAR(100)
);

SELECT COUNT(*) AS Total_Skill_Records
FROM staging_job_skills;

SELECT COUNT(*) FROM staging_jobs;

SELECT *
FROM staging_job_skills
LIMIT 10;

USE Pune_Career_Intelligence;

#insert company information
INSERT INTO Companies (Company_Name)
SELECT DISTINCT Company
FROM staging_jobs
WHERE Company IS NOT NULL
AND TRIM(Company) <> '';

SELECT * FROM Companies;

#insert job information
INSERT INTO Jobs (
    Job_ID,
    Company_ID,
    Job_Title,
    Job_Category,
    Location,
    Experience_Min,
    Experience_Max,
    Salary_Min,
    Salary_Max,
    Average_Salary,
    Experience_Category,
    Employment_Type,
    Posted_Date,
    Source,
    Source_URL,
    Collected_Date,
    Data_Type
)
SELECT
    s.Job_ID,
    c.Company_ID,
    s.Job_Title,
    s.Job_Category,
    s.Location,
    s.Experience_Min,
    s.Experience_Max,
    s.Salary_Min,
    s.Salary_Max,
    s.Average_Salary,
    s.Experience_Category,
    s.Employment_Type,
    s.Posted_Date,
    s.Source,
    s.Source_URL,
    s.Collected_Date,
    s.Data_Type
FROM staging_jobs s
JOIN Companies c
ON TRIM(s.Company) = TRIM(c.Company_Name);

#insert skills
insert ignore into job_skills (Job_ID, Skill_Name)
select Job_ID, trim(Skills)
from staging_job_skills
where Skills is not null
and trim(Skills) <> '';

#Verify final tables
select count(*) as Total_Companies from Companies;
select count(*) as Total_Jobs from Jobs;
select count(*) as Total_Skills from job_skills;

#First SQL Business Analysis
-- which job roles have the highest demand
select Job_Title, count(*) as Total_jobs
from jobs
group by Job_Title
order by Total_Jobs desc;

-- Which Pune locations have more job opportunities?
select Location, count(*) as Total_Jobs
from Jobs
group by Location
order by Total_Jobs desc;

-- What are the top 10 demanded skills?
select Skill_Name, count(distinct Job_ID) as Job_Count
from Job_Skills
group by Skill_Name
order by Job_Count desc
limit 10;

-- How many fresher jobs are available?
select count(*) as Fresher_Jobs
from Jobs
where Experience_Min = 0
and Experience_Max <= 1;

-- What is the average salary by job role?
select Job_Title, round(avg(Average_Salary),2) as Avg_Salary
from jobs
where Average_Salary is not null
group by Job_Title
order by Avg_Salary desc;

-- Skills without a matching job
SELECT COUNT(*) AS Unmatched_Skills
FROM staging_job_skills s
LEFT JOIN Jobs j ON s.Job_ID = j.Job_ID
WHERE j.Job_ID IS NULL;

#Check duplicate skill combinations:
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT CONCAT(Job_ID, '|', TRIM(Skills))) AS Unique_Combinations
FROM staging_job_skills;

-- Fresher job opportunities by role
select Job_Title, count(*) as Fresher_Jobs_By_Role
from jobs
where Experience_Min = 0
and Experience_Max <= 1
group by Job_Title
order by Fresher_Jobs_By_Role desc;

#Find the company name along with its job postings.
select 
	c.Company_Name, 
    j.Job_Title,
    j.Location,
    j.Experience_Category
from Companies c
inner join Jobs j
on c.Company_ID = j.Company_ID
order by c.Company_Name; 

#Advanced SQL – CTE
  -- Find the top five companies by number of job postings. 
 with Company_Jobs as( 
  select 
  c.Company_Name,
  count(j.Job_ID) as total_jobs
  from Companies c
  join Jobs j
  on c.Company_ID = j.Company_ID
  group by c.Company_Name
  )
  select * from Company_Jobs
  order by total_jobs desc
  limit 5;
  
  -- Rank job roles according to their number of postings.
  select Job_Title, count(*) as Total_Jobs,
  rank() over(order by count(*) desc) as Job_Rank
  from Jobs
  group by Job_Title;
  
  -- Create Job Market Summary View
  CREATE OR REPLACE VIEW Job_Market_Summary AS
SELECT
    Job_Title,
    Location,
    COUNT(*) AS Total_Jobs,
    ROUND(AVG(Average_Salary), 2) AS Average_Salary
FROM Jobs
GROUP BY
    Job_Title,
    Location;
    
    -- check view
    SHOW FULL TABLES
WHERE Table_type = 'VIEW';

SELECT *
FROM Job_Market_Summary;

-- Top 10 results:
SELECT *
FROM Job_Market_Summary
ORDER BY Total_Jobs DESC
LIMIT 10;