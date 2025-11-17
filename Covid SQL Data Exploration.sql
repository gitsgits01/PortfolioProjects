SELECT *
FROM CovidDeaths
ORDER BY 3,4


--SELECT *
--FROM CovidVacinations
--ORDER BY 3,4

/*Select the data that we are going to be using*/

SELECT location, date, total_cases, new_cases, total_deaths , population
FROM CovidDeaths
ORDER BY 1, 2

-- looking at Total Cases vs Toal Dealths
-- Shows likelihood of dying if you contract covid in your country
SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercent
FROM CovidDeaths
WHERE location like '%nepal%'
ORDER BY 1,2 


--Looking at total cases vs population
--shows what percentage of population got covid
SELECT location, date, total_cases,population, (total_cases/population)*100 as Casespercentage
FROM CovidDeaths
WHERE location like '%nepal%'
ORDER BY 1,2 

--countries having the highest infection rate compared to population
SELECT 
location, Population, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/population))*100 as Infectedpercentage
FROM CovidDeaths 
GROUP BY location, Population
ORDER BY Infectedpercentage DESC


--showing the top 10 countries with the highest death count per populatiom

SELECT
location, MAX(cast(total_deaths as int)) AS HighestDeathCount, MAX((total_deaths/population))*100 as HighestDeathpercentage
FROM CovidDeaths 
WHERE continent is not null
GROUP BY location
ORDER BY HighestDeathCount DESC

--Lets break things down by continent



--  showing the continent with the highest death count per population
SELECT continent, MAX(cast (total_deaths as int)) as TotalDeathCount
FROM CovidDeaths
WHERE continent is not null
GROUP BY continent
ORDER BY TotalDeathCount DESC

-- Global numbers
SELECT date, SUM(new_cases) totalcases, SUM(cast(new_deaths as int)) totaldeaths, SUM(cast(new_deaths as int))/ SUM(new_cases)*100 as DeathPercentage
FROM CovidDeaths
Where continent is not null
GROUP BY date
order by 1,2

--CovidVacinnations
SELECT * 
FROM CovidDeaths d
join CovidVacinations v
on d.location= v.location AND 
d.date = v.date


-- Looking at total population and vacinnations

WITH PAV (continent, location, date, population,new_vaccinations, RollingVaccinations) as
(
SELECT d.continent,d.location, d.date, d.population,  v.new_vaccinations
,SUM(cast(v.new_vaccinations as int)) OVER (PARTITION BY d.location Order by d.date) as RollingVaccinations
-- (RollingVaccinations/d.population)*100
FROM CovidDeaths d
join CovidVacinations v
	on d.location= v.location AND 
	d.date = v.date
where d.continent is not null
--order by 2,3
)



-- Using CTE
SELECT *, (RollingVaccinations/population)*100
FROM PAV


--Temp Tables
 
 DROP TABLE IF EXISTS #PercentPopuVacc
 CREATE TABLE #PercentPopuVacc
 (
 continent nvarchar (255),
 location nvarchar (255),
 Date datetime,
 Population numeric,
 New_vaccinations numeric,
 RollingVaccinations numeric
 )
 Insert INTO #PercentPopuVacc 
 SELECT d.continent,d.location, d.date, d.population,  v.new_vaccinations
,SUM(cast(v.new_vaccinations as int)) OVER (PARTITION BY d.location Order by d.date) as RollingVaccinations
-- (RollingVaccinations/d.population)*100
FROM CovidDeaths d
join CovidVacinations v
	on d.location= v.location AND 
	d.date = v.date
where d.continent is not null
--order by 2,3
 

 SELECT *, (RollingVaccinations/population)*100
FROM #PercentPopuVacc

--Creating view to store data for later visualization
CREATE View PercentPopuVacc as
 SELECT d.continent,d.location, d.date, d.population,  v.new_vaccinations
,SUM(cast(v.new_vaccinations as int)) OVER (PARTITION BY d.location Order by d.date) as RollingVaccinations
-- (RollingVaccinations/d.population)*100
FROM CovidDeaths d
join CovidVacinations v
	on d.location= v.location AND 
	d.date = v.date
where d.continent is not null
--order by 2,3

SELECT *
FROM PercentPopuVacc