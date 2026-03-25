Select *
From PortfolioProject..CovidDeaths$
where continent is not null 
order by 3,4

Select *
From PortfolioProject..CovidVaccinations$
order by 3,4

Select Location, date, total_cases,new_cases, total_deaths,population
From PortfolioProject..CovidDeaths$
order by 1,2


-- Looking at Total cases vs Total Deaths
-- Shows Likelihood of dying if you contract covid in yout country

Select Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
From PortfolioProject..CovidDeaths$
Where Location like '%states%'
order by 1,2


-- Looking at total cases vs Population
-- Shows what percntage of population got covid 

Select Location, date, population, total_cases, (total_cases/population)*100 as PercentPopulationInfected
From PortfolioProject..CovidDeaths$
-- Where Location like '%states%'
order by 1,2


-- looking at countries with Highest Infection Rate compared to Population

Select Location, Population, MAX (total_cases) as HighestInfectionCount, Max ((total_cases/population)) *100 as
 PercentPopulationInfected
From PortfolioProject..CovidDeaths$
--Where location like '%states%'
Group by location, population
order by PercentPopulationInfected desc

-- Showing Countries with Highest Death Count per Population

Select Location, MAX (cast(Total_deaths as int)) as TotalDeathCount
From PortfolioProject.. CovidDeaths$
--Where location like '%states%'
where continent is not null 
Group by Location
order by TotalDeathCount desc

-- Lets break it down by continent
-- showing continents with the highest death count per population

Select continent, MAX (cast(Total_deaths as int)) as TotalDeathCount
From PortfolioProject.. CovidDeaths$
--Where location like '%states%'
where continent is not null 
Group by continent
order by TotalDeathCount desc

-- GLOBAL NUMBERS

 Select SUM(new_cases) as total_cases, SUM(cast (new_deaths as int)) as total_deaths, SUM(cast 
 (new_deaths as int))/SUM (New_Cases) *100 as DeathPercentage
 From PortfolioProject.. CovidDeaths$
 --Where location like %states%'
 where continent is not null
-- Group By date
 order by 1,2


--looking at total population vs vaccinations

Select dea.continent , dea.location , dea.date, dea.population, vac.new_vaccinations
, SUM(Cast( vac.new_vaccinations as int)) over (partition by dea.location Order
by dea.location, dea.date) as RollingPeopleVaccinated 

From PortfolioProject..CovidDeaths$ dea
join PortfolioProject..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
order by 2,3

-- Use CTE

With PopvsVac (continent, location, date, population, New_vaccinations, rollingpeoplevacinated)
as
(
Select dea.continent , dea.location , dea.date, dea.population, vac.new_vaccinations
, SUM(Cast( vac.new_vaccinations as int)) over (partition by dea.location Order
by dea.location, dea.date) as RollingPeopleVaccinated 

From PortfolioProject..CovidDeaths$ dea
join PortfolioProject..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
-- order by 2,3
)
Select *, (rollingpeoplevacinated/population)*100
from PopvsVac

-- temp table
-- always add drop for temp tables to run multiple excutions

DROP TABLE IF EXISTS #PercentPopulationVacinated
Create Table #PercentPopulationVacinated
(
 Continent nvarchar (255),
 Location nvarchar (255) ,
 Date datetime,
 Population numeric,
New_vaccinations numeric,
 RollingPeopleVaccinated numeric
 )
 Insert into #PercentPopulationVacinated
Select dea.continent , dea.location , dea.date, dea.population, vac.new_vaccinations
, SUM(Cast( vac.new_vaccinations as int)) over (partition by dea.location Order
by dea.location, dea.date) as RollingPeopleVaccinated 

From PortfolioProject..CovidDeaths$ dea
join PortfolioProject..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
-- order by 2,3

Select *, (RollingPeopleVaccinated/population)*100
from #PercentPopulationVacinated

-- Creating view to store data for later visulizations

Create View PercentPopulationVacinated as
Select dea.continent , dea.location , dea.date, dea.population, vac.new_vaccinations
, SUM(Cast( vac.new_vaccinations as int)) over (partition by dea.location Order
by dea.location, dea.date) as RollingPeopleVaccinated 

From PortfolioProject..CovidDeaths$ dea
join PortfolioProject..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
-- order by 2,3


USE PortfolioProject
GO

DROP VIEW IF EXISTS PercentPopulationVacinated
GO

Create View PercentPopulationVacinated as
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(Cast(vac.new_vaccinations as int)) over (partition by dea.location Order
by dea.location, dea.date) as RollingPeopleVaccinated 
From PortfolioProject..CovidDeaths$ dea
join PortfolioProject..CovidVaccinations$ vac
    on dea.location = vac.location
    and dea.date = vac.date
where dea.continent is not null


Select *
From PercentPopulationVacinated