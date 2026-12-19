# Share of the population using the Internet - Data package

This data package contains the data that powers the chart ["Share of the population using the Internet"](https://ourworldindata.org/grapher/share-of-individuals-using-the-internet?v=1&csvType=full&useColumnShortNames=false) on the Our World in Data website. It was downloaded on December 19, 2026.

### Active Filters

A filtered subset of the full data was downloaded. The following filters were applied:

## CSV structure

Each row is an observation for an entity (usually a country or region) at a timepoint.

- "Entity" — the name of the entity, e.g. "United States".
- "Code" — our internal entity code. For most countries this is the [ISO alpha-3](https://en.wikipedia.org/wiki/ISO_3166-1_alpha-3) code, e.g. "USA"; historical and other non-standard entities get a custom code.
- "Year" or "Day" — the timepoint. Annual data has a "Year" column holding an integer year; otherwise a "Day" column holds a date string in the form "YYYY-MM-DD".
- The final column is the data column — the time series that powers the chart. Downloaded with the "full data" option it corresponds to the time series below; with "only selected data visible in the chart" it is transformed depending on the chart type, so the correspondence may be less direct.


## Metadata.json structure

The .metadata.json file contains metadata about the data package. The "charts" key contains information to recreate the chart, like the title, subtitle etc. The "columns" key contains information about each of the columns in the csv, like the unit, timespan covered, citation for the data etc.

## How we process data at Our World in Data

Our World in Data is almost never the original producer of the data - almost all of the data we use has been compiled by others. If you want to re-use data, it is your responsibility to ensure that you adhere to the sources' license and to credit them correctly. Please note that a single time series may have more than one source - e.g. when we stitch together data from different time periods by different producers or when we calculate per capita metrics using population data from a second source.

Preparing this data involves several processing steps. Depending on the data, this can include standardizing country names and world region definitions, converting units, calculating derived indicators such as per capita measures, as well as adding or adapting metadata such as the name or the description given to an indicator.
[Read about our data pipeline](https://docs.owid.io/projects/etl/).

## Detailed information about the data


### Share of the population using the Internet – International Telecommunication Union
Share of the population who used the Internet in the last three months.
Last updated: July 27, 2026  
Next expected update: January 2027  
Date range: 1990–2025  
Unit: % of population  
Source: World Telecommunication/ICT Indicators Database - International Telecommunication Union (ITU), via World Bank (2026) – with major processing by Our World in Data  

#### How to cite this data

World Telecommunication/ICT Indicators Database - International Telecommunication Union (ITU), via World Bank (2026) – with major processing by Our World in Data

#### What you should know about this data
- An Internet user is defined by the International Telecommunication Union as anyone who has accessed the Internet from any location in the last three months.
- This can be from any type of device, including a computer, mobile phone, personal digital assistant, games machine, digital TV, and other technological devices.
- We calculated the figures for Africa, Asia, Europe, North America, South America, and Oceania [ourselves](https://ourworldindata.org/world-region-map-definitions#our-world-in-data), and only show a year for a continent if countries with data make up at least 90% of its population.

#### How this data is described by its producers
Internet users are individuals who have used the Internet (from any location) in the last 3 months. The Internet can be used via a computer, mobile phone, personal digital assistant, games machine, digital TV etc.
Limitations and exceptions: Operators have traditionally been the main source of telecommunications data, so information on subscriptions has been widely available for most countries. This gives a general idea of access, but a more precise measure is the penetration rate - the share of households with access to telecommunications. During the past few years more information on information and communication technology use has become available from household and business surveys. Also important are data on actual use of telecommunications services. Ideally, statistics on telecommunications (and other information and communications technologies) should be compiled for all three measures: subscriptions, access, and use. The quality of data varies among reporting countries as a result of differences in regulations covering data provision and availability.
Discrepancies may also arise in cases where the end of a fiscal year differs from that used by ITU, which is the end of December of every year. A number of countries have fiscal years that end in March or June of every year.
Statistical concept and methodology: The Internet is a world-wide public computer network. It provides access to a number of communication services including the World Wide Web and carries email, news, entertainment and data files, irrespective of the device used (not assumed to be only via a computer - it may also be by mobile phone, PDA, games machine, digital TV etc.). Access can be via a fixed or mobile network. For additional/latest information on sources and country notes, please also refer to: https://www.itu.int/en/ITU-D/Statistics/Pages/stat/default.aspx
[Text from [World Bank World Development Indicators metadata](https://databank.worldbank.org/metadataglossary/world-development-indicators/series/IT.NET.USER.ZS)]

#### Notes on our processing step for this indicator
For Africa, Asia, Europe, North America, South America, and Oceania, we calculated the share ourselves, using [our definition of the continents](https://ourworldindata.org/world-region-map-definitions#our-world-in-data). For each continent and year, we took the average of the shares of the countries with data, weighted by each country's population. This assumes that countries without data have the same share as the rest of their continent.

We only kept a year for a continent if the countries with data make up at least 90% of its population. This removes 2025 for every continent, some or all of the years 1991–1995 depending on the continent, and 2002–2004 for Oceania, when there is no data for Australia.

All population figures come from the World Development Indicators. Countries that the World Development Indicators do not cover, such as Taiwan, are not included in the continents.

Figures for the world and for the World Bank's regions and income groups come from the World Bank.


## Sources

These are the sources behind the data in this package. Each time series above names the ones it draws on in its citation.

### World Telecommunication/ICT Indicators Database - International Telecommunication Union (ITU), via World Bank – World Development Indicators

The World Development Indicators (WDI) database, published by the World Bank, is a comprehensive collection of global development data, providing key economic, social, and environmental statistics. It includes over 1,500 indicators covering more than 200 countries and territories, with data spanning several decades. WDI serves as a vital resource for policymakers, researchers, businesses, and analysts seeking to understand global trends and make data-driven decisions. The database covers a wide range of topics, including economic growth, education, health, poverty, trade, energy, infrastructure, governance, and environmental sustainability. The indicators are sourced from reputable national and international agencies, ensuring high-quality, consistent, and comparable data. Users can access the database through interactive online tools, API services, and downloadable datasets, facilitating detailed analysis and visualization. WDI is also used for tracking progress on the Sustainable Development Goals (SDGs) and other global development initiatives. By providing accessible and reliable statistics, it helps to inform policy discussions and strategies globally. Whether for academic research, policy planning, or economic analysis, the World Development Indicators database is an essential tool for understanding and addressing global development challenges.

Producer: World Telecommunication/ICT Indicators Database - International Telecommunication Union (ITU), via World Bank  
Published: 2026-07-15  
Retrieved on: 2026-07-27  
Retrieved from: https://data.worldbank.org/indicator/IT.NET.USER.ZS  
Direct download: https://databankfiles.worldbank.org/public/ddpext_download/WDI_CSV.zip  
License: CC BY 4.0 (https://datacatalog.worldbank.org/search/dataset/0037712/World-Development-Indicators)  

Citation: World Telecommunication/ICT Indicators Database, International Telecommunication Union (ITU), uri: https://datahub.itu.int/. Indicator IT.NET.USER.ZS (https://data.worldbank.org/indicator/IT.NET.USER.ZS). World Development Indicators – World Bank (2026). Accessed on 2026-07-27.

    