--SELECT *
--FROM covid_project..CovidVaccinations

--SELECT *
--FROM covid_project..CovidDeaths

SELECT Location, date, total_cases, new_cases, total_deaths, population
  FROM covid_project..CovidDeaths
  ORDER BY 1,2



 --Looking at Total Cases vs Total Deaths
 --Shows likelihood of dying if you contract Covid in Portugal

SELECT Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
FROM covid_project..CovidDeaths
WHERE location like 'portugal'
ORDER BY 1,2



--Looking at Total Cases vs Population
--Shows what percentage of population in Portugal got Covid

SELECT Location, date, population, total_cases, (total_cases/population)*100 as percentage_population_infected
FROM covid_project..CovidDeaths
WHERE location like 'portugal'
ORDER BY 1,2



--Looking at Countries with Highest Infection Rate compared to Population

SELECT Location, population, MAX(total_cases) as HighestInfectionCount, MAX((total_cases/population))*100 as percentage_population_infected
FROM covid_project..CovidDeaths
GROUP BY location, population
ORDER BY percentage_population_infected DESC


--Showing Countries with Highest Death Count per Population

SELECT Location, MAX(CAST(total_deaths as int)) as TotalDeathCount
FROM covid_project..CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY TotalDeathCount DESC


--Showing Continents with Highest Death Count per Population

SELECT continent, MAX(CAST(total_deaths as int)) as TotalDeathCount
FROM covid_project..CovidDeaths
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC


-- GLOBAL NUMBERS

SELECT  SUM(new_cases) as total_cases, SUM(CAST(new_deaths as int)) total_deaths, SUM(CAST(new_deaths as int))/SUM(new_cases)*100 as DeathPercentage
FROM covid_project..CovidDeaths
WHERE continent IS NOT NULL
--GROUP BY date
ORDER BY 1,2


-- Looking at Total Population vs Vaccinations
-- Rolling count on vaccinations

With PopvsVac as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CAST(vac.new_vaccinations as int)) OVER (PARTITION BY dea.location order by dea.date) as rolling_people_vaccinated
FROM covid_project..CovidDeaths as dea
JOIN covid_project..CovidVaccinations as vac
	ON dea.location = vac.location
	and dea.date = vac.date
WHERE dea.continent IS NOT NULL
)
SELECT *, (rolling_people_vaccinated/population)*100 as vaccinated_percentage
FROM PopvsVac


-- TEMP TABLE

DROP TABLE IF EXISTS #PercentPopulationVacinated
CREATE TABLE #PercentPopulationVacinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
rolling_people_vaccinated numeric
)
INSERT INTO #PercentPopulationVacinated
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CAST(vac.new_vaccinations as int)) OVER (PARTITION BY dea.location order by dea.date) as rolling_people_vaccinated
FROM covid_project..CovidDeaths as dea
JOIN covid_project..CovidVaccinations as vac
	ON dea.location = vac.location
	and dea.date = vac.date
WHERE dea.continent IS NOT NULL

SELECT *, (rolling_people_vaccinated/population)*100 as vaccinated_percentage
FROM #PercentPopulationVacinated


-- CREATE VIEW TO STORE DATA FOR LATER VISUALIZATIONS

CREATE VIEW PercentPopulationVaccinated as
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
SUM(CAST(vac.new_vaccinations as int)) OVER (PARTITION BY dea.location order by dea.date) as rolling_people_vaccinated
FROM covid_project..CovidDeaths as dea
JOIN covid_project..CovidVaccinations as vac
	ON dea.location = vac.location
	and dea.date = vac.date
WHERE dea.continent IS NOT NULL
