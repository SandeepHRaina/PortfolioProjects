Select *
From PortfolioProjects..CovidDeaths
Where continent is not null
Order by 3,4


--Select *
--From PortfolioProjects..CovidVaccinations
--Order by 3,4

--Select Data for Project

Select Location,Date,total_cases,new_cases,total_deaths,population
From PortfolioProjects..CovidDeaths
Order by 1,2

--Looking at Total Cases vs Total Deaths
-- Shoes Likelihood of dying if you contract covid in your country

Select location,date,total_cases,total_deaths,(total_deaths/total_cases)*100 as DeathPercentage
From PortfolioProjects..CovidDeaths
where Location like '%India%'
Order by 1,2

-- Looking at Total Cases vs Population
-- Shows what percentage of population got Covid
Select location,date,population,total_cases,(total_cases/population)*100 as DeathPercentage
From PortfolioProjects..CovidDeaths
--where Location like '%India%'
Order by 1,2

-- Looking at Countries with Highest Infection Rate compared to Population
Select location,population,MAX(total_cases) as HighestInfectionCount,MAX(total_cases/population)*100 as PercentPopulationInfected
From PortfolioProjects..CovidDeaths
--where Location like '%India%'
Group by location, population
Order by PercentPopulationInfected desc


-- Showing Countries with Highest Death Count per Population

Select location, MAX(Cast(Total_deaths as int)) as TotalDeathCount
From PortfolioProjects..CovidDeaths
--where Location like '%India%'
Where continent is not null
Group by location, population
Order by TotalDeathCount desc

-- BREAK THINGS DOWN BY CONTINENT

Select continent, MAX(Cast(Total_deaths as int)) as TotalDeathCount
From PortfolioProjects..CovidDeaths
--where Location like '%India%'
Where continent is not null
Group by continent
Order by TotalDeathCount desc


-- Showing Continents with the highest death count per population

Select continent, MAX(Cast(Total_deaths as int)) as TotalDeathCount
From PortfolioProjects..CovidDeaths
--where Location like '%India%'
Where continent is not null
Group by continent
Order by TotalDeathCount desc


-- GLOBAL NUMBERS

Select date,SUM(new_cases) as total_cases,SUM(cast(new_deaths as int)) as total_deaths,SUM(CAST(new_deaths as int))/SUM(new_cases)*100 as DeathPercentage
From PortfolioProjects..CovidDeaths
--where Location like '%India%'
Where continent is not null
Group by date
Order by 1,2


-- Total Population vs Vaccinations

Select dea.continent,dea.location,dea.date,dea.population, vac.new_vaccinations
,SUM(convert(int,vac.new_vaccinations)) Over (Partition by dea.Location order by dea.location,dea.date) as RollingPeopleVaccinated
From PortfolioProjects..CovidDeaths dea
Join PortfolioProjects..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not null
Order by 2,3


-- USE CTE

With PopvsVac(Continent,location,Date,Population,New_Vaccinations,RollingPeopleVaccinated)
as 
(
Select dea.continent,dea.location,dea.date,dea.population, vac.new_vaccinations
,SUM(convert(int,vac.new_vaccinations)) Over (Partition by dea.Location order by dea.location,dea.date) as RollingPeopleVaccinated
From PortfolioProjects..CovidDeaths dea
Join PortfolioProjects..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not null
--Order by 2,3
)
Select * ,(RollingPeopleVaccinated/Population)*100
from popvsVac


-- TEMP TABLE

DROP Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population Numeric,
New_vaccination numeric,
RollingPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated
Select dea.continent,dea.location,dea.date,dea.population, vac.new_vaccinations
,SUM(convert(int,vac.new_vaccinations)) Over (Partition by dea.Location order by dea.location,dea.date) as RollingPeopleVaccinated
From PortfolioProjects..CovidDeaths dea
Join PortfolioProjects..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
--Where dea.continent is not null
--Order by 2,3
Select * ,(RollingPeopleVaccinated/Population)*100
from #PercentPopulationVaccinated

-- Creating View to store data for Later Visulization

Create view PercentPopulationVaccinated as 
Select dea.continent,dea.location,dea.date,dea.population, vac.new_vaccinations
,SUM(convert(int,vac.new_vaccinations)) Over (Partition by dea.Location order by dea.location,dea.date) as RollingPeopleVaccinated
From PortfolioProjects..CovidDeaths dea
Join PortfolioProjects..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date
Where dea.continent is not null
--Order by 2,3


