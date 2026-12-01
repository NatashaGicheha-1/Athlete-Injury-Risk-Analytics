-- =====================================================
-- ATHLETE INJURY RISK ANALYTICS PROJECT
-- =====================================================
-- SECTION 1: IMPORT DATASET
-- =====================================================

-- Create database

CREATE DATABASE sports_analytics;

-- Use database to create tables

USE sports_analytics;

-- Create athlete table

CREATE TABLE athletes (
    athlete_id INT PRIMARY KEY,
    name VARCHAR(100),
    country VARCHAR(50),
    sport VARCHAR(50),
    gender VARCHAR(10),
    age INT,
    height_m DECIMAL(3,2),
    weight_kg INT,
    experience_years INT
);

-- Create weekly monitoring table

CREATE TABLE weekly_monitoring (
    athlete_id INT,
    week INT,
    training_hours DECIMAL(4,1),
    rpe INT,
    sleep_hours DECIMAL(3,1),
    fatigue_score INT,
    resting_hr INT,
    injury INT
);

-- Verify table structure after importing data

DESCRIBE athletes;

DESCRIBE weekly_monitoring;

-- Calculate total athletes in the study

SELECT COUNT(*) AS total_athletes
FROM athletes;

-- Calculate total monitoring observations

SELECT COUNT(*) AS total_observations
FROM weekly_monitoring;

-- =====================================================
-- SECTION 2: TRAINING LOAD ANALYSIS
-- Research Question:
-- What training load is linked to the most injuries?
-- =====================================================

-- Calculate the average training load across all observations

SELECT
    ROUND(AVG(training_hours * rpe),2)
    AS average_training_load
FROM weekly_monitoring;

-- Compare training load between injured and
-- non-injured athletes

SELECT
    injury,
    ROUND(AVG(training_hours * rpe),2)
    AS average_training_load
FROM weekly_monitoring
GROUP BY injury;

-- Compare injury rates across training load categories

SELECT
    CASE
        WHEN training_hours * rpe < 50 THEN 'Low'
        WHEN training_hours * rpe BETWEEN 50 AND 80 THEN 'Moderate'
        ELSE 'High'
    END AS load_category,
    ROUND(AVG(injury) * 100,2)
    AS injury_rate_percent
FROM weekly_monitoring
GROUP BY load_category
ORDER BY injury_rate_percent DESC;

-- =====================================================
-- SECTION 3: SLEEP ANALYSIS
-- Research Question:
-- How much sleep is linked to the fewest injuries?
-- =====================================================
-- Compare average sleep duration between injured  and non-injured athletes
SELECT
    injury,
    ROUND(AVG(sleep_hours),2)
    AS average_sleep
FROM weekly_monitoring
GROUP BY injury;

-- Compare injury rates across sleep categories

SELECT
    CASE
        WHEN sleep_hours < 6 THEN 'Less than 6'
        WHEN sleep_hours BETWEEN 6 AND 8 THEN '6-8'
        ELSE 'More than 8'
    END AS sleep_category,
    ROUND(AVG(injury) * 100,2)
    AS injury_rate_percent
FROM weekly_monitoring
GROUP BY sleep_category
ORDER BY injury_rate_percent DESC;

-- =====================================================
-- SECTION 4: FATIGUE ANALYSIS
-- Research Question:
-- When does fatigue start increasing injury risk?
-- =====================================================

-- Compare fatigue levels between injured
-- and non-injured athletes

SELECT
    injury,
    ROUND(AVG(fatigue_score),2)
    AS average_fatigue
FROM weekly_monitoring
GROUP BY injury;

-- Compare injury rates across fatigue categories

SELECT
    CASE
        WHEN fatigue_score <= 3 THEN 'Low'
        WHEN fatigue_score BETWEEN 4 AND 6 THEN 'Moderate'
        ELSE 'High'
    END AS fatigue_category,
    ROUND(AVG(injury) * 100,2)
    AS injury_rate_percent
FROM weekly_monitoring
GROUP BY fatigue_category
ORDER BY injury_rate_percent DESC;

-- =====================================================
-- SECTION 5: WORKLOAD RANKING ANALYSIS
-- Research Question:
-- Which athletes are exposed to the highest workloads?
-- =====================================================

-- Identify athletes with the highest average training load

SELECT
    athlete_id,
    ROUND(AVG(training_hours * rpe),2)
    AS average_training_load
FROM weekly_monitoring
GROUP BY athlete_id
ORDER BY average_training_load DESC
LIMIT 10;

-- =====================================================
-- SECTION 6: INJURY ANALYSIS
-- Research Question:
-- How common are injuries among athletes?
-- =====================================================

-- Calculate the overall injury rate

SELECT
    ROUND(AVG(injury) * 100,2)
    AS injury_rate_percent
FROM weekly_monitoring;

-- =====================================================
-- SECTION 7: SPORT ANALYSIS
-- Research Question:
-- Which sports have the most injuries?
-- =====================================================

-- Compare injury rates across sports

SELECT
    a.sport,
    ROUND(AVG(m.injury) * 100,2)
    AS injury_rate_percent
FROM athletes a
JOIN weekly_monitoring m
ON a.athlete_id = m.athlete_id
GROUP BY a.sport
ORDER BY injury_rate_percent DESC;

-- Compare average sleep duration across sports

SELECT
    a.sport,
    ROUND(AVG(m.sleep_hours),2)
    AS average_sleep
FROM athletes a
JOIN weekly_monitoring m
ON a.athlete_id = m.athlete_id
GROUP BY a.sport
ORDER BY average_sleep DESC;

-- Compare average fatigue levels across sports

SELECT
    a.sport,
    ROUND(AVG(m.fatigue_score),2)
    AS average_fatigue
FROM athletes a
JOIN weekly_monitoring m
ON a.athlete_id = m.athlete_id
GROUP BY a.sport
ORDER BY average_fatigue DESC;

-- =====================================================
-- SECTION 8: ATHLETE RISK ANALYSIS
-- Research Question:
-- Which athletes need the most monitoring?
-- =====================================================

-- Identify athletes with the highest fatigue levels

SELECT
    athlete_id,
    ROUND(AVG(fatigue_score),2)
    AS average_fatigue
FROM weekly_monitoring
GROUP BY athlete_id
ORDER BY average_fatigue DESC
LIMIT 10;

-- Identify athletes with the highest training loads

SELECT
    athlete_id,
    ROUND(AVG(training_hours * rpe),2)
    AS average_training_load
FROM weekly_monitoring
GROUP BY athlete_id
ORDER BY average_training_load DESC
LIMIT 10;

-- Identify athletes with the highest injury frequency.
-- Athletes with repeated injuries may require
-- additional monitoring and intervention.

SELECT
    athlete_id,
    SUM(injury) AS total_injuries
FROM weekly_monitoring
GROUP BY athlete_id
ORDER BY total_injuries DESC
LIMIT 10;

-- =====================================================
-- SECTION 9: SLEEP RISK ANALYSIS
-- Research Question:
-- Which athletes get the least sleep?
-- =====================================================

-- Identify athletes with the lowest average sleep duration

SELECT
    athlete_id,
    ROUND(AVG(sleep_hours),2)
    AS average_sleep
FROM weekly_monitoring
GROUP BY athlete_id
ORDER BY average_sleep ASC
LIMIT 10;

-- =====================================================
-- SECTION 10: INJURY TREND ANALYSIS
-- Research Question:
-- How does injury risk change over time?
-- =====================================================

-- Track injury rates throughout
-- the 24-week monitoring period

SELECT
    week,
    ROUND(AVG(injury) * 100,2)
    AS injury_rate_percent
FROM weekly_monitoring
GROUP BY week
ORDER BY week;

-- =====================================================
-- SECTION 11: DEMOGRAPHIC RISK ANALYSIS
-- Research Question:
-- Do age and experience affect injury risk?
-- =====================================================

-- Compare average age between injured
-- and non-injured athletes

SELECT
    injury,
    ROUND(AVG(age),2)
    AS average_age
FROM athletes a
JOIN weekly_monitoring w
ON a.athlete_id = w.athlete_id
GROUP BY injury;

-- Compare average experience between injured
-- and non-injured athletes

SELECT
    injury,
    ROUND(AVG(experience_years),2)
    AS average_experience
FROM athletes a
JOIN weekly_monitoring w
ON a.athlete_id = w.athlete_id
GROUP BY injury;

-- =====================================================
-- SECTION 12: EXECUTIVE SUMMARY METRICS
-- Research Question:
-- What are the key characteristics of the dataset?
-- =====================================================

-- Calculate total athletes

SELECT COUNT(*) AS total_athletes
FROM athletes;

-- Calculate total observations

SELECT COUNT(*) AS total_observations
FROM weekly_monitoring;

-- Calculate average training load

SELECT
    ROUND(AVG(training_hours * rpe),2)
    AS average_training_load
FROM weekly_monitoring;

-- Calculate average sleep duration

SELECT
    ROUND(AVG(sleep_hours),2)
    AS average_sleep
FROM weekly_monitoring;

-- Calculate average fatigue level

SELECT
    ROUND(AVG(fatigue_score),2)
    AS average_fatigue
FROM weekly_monitoring;

-- Calculate average resting heart rate

SELECT
    ROUND(AVG(resting_hr),2)
    AS average_resting_hr
FROM weekly_monitoring;