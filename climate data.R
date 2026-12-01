
setwd("C:/Users/DG/Downloads")
list.files()
unzip("annual-temperature-anomalies.zip")
unzip("average-exposure-pm25-pollution.zip")
dir.create("climate_data")

unzip("annual-temperature-anomalies.zip", exdir = "climate_data")
unzip("average-exposure-pm25-pollution.zip", exdir = "climate_data")

file.copy(c("WB_ESG_EN_ATM_CO2E_PC.csv",
            "WB_WDI_SP_DYN_LE00_IN.csv"),
          "climate_data")

setwd("climate_data")
list.files()
library(tidyverse)
temp<-read_csv("annual-temperature-anomalies.csv")
pm25<-read_csv("average-exposure-pm25-pollution.csv")
co2<-read_csv("WB_ESG_EN_ATM_CO2E_PC.csv")
life<-read_csv("WB_WDI_SP_DYN_LE00_IN.csv")
setwd("C:/Users/DG/Downloads/climate_data")
temp<-temp %>% 
  select(country=Entity,code=Code,year=Year,
         temp_anomaly=`Temperature anomaly`)

pm25 <- pm25 %>%
  select(country = Entity, code = Code, year = Year, pm25 = 4)

co2 <- co2 %>%
  select(code = REF_AREA, year = TIME_PERIOD, co2_pc = OBS_VALUE)

life <- life %>%
  select(code = REF_AREA, year = TIME_PERIOD, life_exp = OBS_VALUE)

pm25 <- pm25 %>%
  filter(!is.na(code),
         !str_starts(code, "OWID"),
         !str_starts(code, "WB_"))

n_distinct(pm25$country)

master <- pm25 %>%
  left_join(temp %>% select(code, year, temp_anomaly),
            by = c("code", "year")) %>%
  left_join(co2,  by = c("code", "year")) %>%
  left_join(life, by = c("code", "year")) %>%
  filter(year >= 1990, year <= 2020)


glimpse(master)
colSums(is.na(master))
n_distinct(master$country)
nrow(master)
master %>% count(code, year) %>% filter(n > 1)

write_csv(master, "master_data.csv")
library(tidyverse)
master<-read_csv("master_data.csv")
master %>%
  group_by(country) %>%
  summarise(na_temp=sum(is.na(temp_anomaly)),
            na_co2=sum(is.na(co2_pc)),
           na_life=sum(is.na(life_exp))) %>%
  arrange(desc(na_temp)) %>%
  head(15)
summary(master)
trend<-master %>%
  group_by(year) %>%
  summarise(pm25=mean(pm25,na.rm=TRUE),
            temp=mean(temp_anomaly,na.rm=TRUE),
            co2=mean(co2_pc,na.rm=TRUE),
            life=mean(life_exp,na.rm=TRUE))
ggplot(trend,aes(year,pm25))+
  geom_line(linewidth=1)+
  geom_point()+
  labs(title="Global average PM2.5(1990-2020)",
       x="Year",y="PM2.5(ug/m^3)")
 ggplot(trend,aes(year,temp))+
   geom_line(linewidth=1,color="purple") +
   geom_point(color="purple")+
   labs(title="Global average temperature anomaly (1990-2020)",
        x="Year",y="Anomaly(Celsius)")
 
 library(tidyverse)
 
 
 analysis <- master %>%
   drop_na(temp_anomaly, co2_pc, life_exp)
 
 nrow(analysis)
 n_distinct(analysis$country)
 
 analysis %>%
   select(pm25, temp_anomaly, co2_pc, life_exp) %>%
   cor(method = "spearman") %>%
   round(2)
 
 ggplot(analysis, aes(co2_pc, pm25)) +
   geom_point(alpha = 0.3) +
   scale_x_log10() +
   geom_smooth(method = "lm") +
   labs(title = "CO2 per capita vs PM2.5",
        x = "CO2 per capita (log scale)", y = "PM2.5 (ug/m3)")
 
 ggplot(analysis, aes(pm25, life_exp)) +
   geom_point(alpha = 0.3) +
   geom_smooth(method = "lm") +
   labs(title = "PM2.5 vs Life expectancy",
        x = "PM2.5 (ug/m3)", y = "Life expectancy (years)") 
 change<-master%>%
   filter(year %in%c(1990,2020)) %>%
   select(country,code,year,pm25,life_exp)%>%
   pivot_wider(names_from=year,
               values_from=c(pm25,life_exp))%>%
   mutate(life_change=life_exp_2020-life_exp_1990,
          pm25_change=pm25_2020-pm25_1990)
 names(change)
 change %>% 
   arrange(desc(pm25_change)) %>%
   select(country,pm25_1990,pm25_2020,pm25_change) %>%
   head(10)
 change%>%
   arrange(pm25_change) %>%
   select(country,pm25_1990,pm25_2020,pm25_change) %>%
   head(10)
 ggplot(change,aes(pm25_change,life_change))+
   geom_point(alpha=0.6)+
   geom_hline(yintercept = 0,linetype = "dashed")+
   geom_vline(xintercept = 0,linetype = "dashed")+
   geom_smooth(method="lm")+
   labs(title= "change in PM2.5 vs change in life expectancy(1990-2020)",
        x="change in PM2.5(ug/m3)",
        y="change in life expectancy(years)")
 
 cor(change$pm25_change,change$life_change,
     use="complete.obs",method="spearman")
 cor.test(change$pm25_change,change$life_change,
          method="spearman",use="complete.obs",exact=FALSE)
 names(temp)
 head(temp)
 library(tidyverse)
 global_temp <- temp %>%
   group_by(year) %>%
   summarise(mean_anomaly = mean(temp_anomaly, na.rm = TRUE))
 
 p1 <- ggplot(global_temp, aes(year, mean_anomaly)) +
   geom_line() +
   geom_smooth(method = "lm") +
   labs(title = "Average temperature anomaly over time",
        x = "Year", y = "Temperature anomaly (°C)")
 p1
 
 temp_9020 <- global_temp %>% filter(year >= 1990, year <= 2020)
 m_temp <- lm(mean_anomaly ~ year, data = temp_9020)
 summary(m_temp)
 coef(m_temp)["year"] * 10
 
 global_pm <- pm25 %>%
   group_by(year) %>%
   summarise(mean_pm25 = mean(pm25, na.rm = TRUE))
 
 p2 <- ggplot(global_pm, aes(year, mean_pm25)) +
   geom_line() +
   geom_smooth(method = "lm") +
   labs(title = "Average PM2.5 exposure over time",
        x = "Year", y = "PM2.5 (ug/m3)")
 p2
 temp_change <- temp %>%
   mutate(period = case_when(year >= 1988 & year <= 1992 ~ "start",
                             year >= 2016 & year <= 2020 ~ "end")) %>%
   filter(!is.na(period)) %>%
   group_by(country, period) %>%
   summarise(m = mean(temp_anomaly, na.rm = TRUE), .groups = "drop") %>%
   pivot_wider(names_from = period, values_from = m) %>%
   mutate(temp_change = end - start)
 
 change2 <- change %>% left_join(temp_change, by = "country")
 
 p3 <- ggplot(change2, aes(temp_change, pm25_change)) +
   geom_point(alpha = 0.6) +
   geom_smooth(method = "lm") +
   labs(title = "Temperature change vs PM2.5 change (1990-2020)",
        x = "Change in temperature anomaly (°C)",
        y = "Change in PM2.5 (ug/m3)")
 p3
 
 cor.test(change2$temp_change, change2$pm25_change,
          method = "spearman", use = "complete.obs", exact = FALSE)
 model1 <- lm(life_change ~ pm25_change, data = change2)
 model2 <- lm(life_change ~ pm25_change + temp_change, data = change2)
 summary(model1)
 summary(model2)
 AIC(model1, model2)
 
 par(mfrow = c(2, 2))
 plot(model2)
 par(mfrow = c(1, 1))
 country_codes <- temp %>% distinct(country, code)
 
 co2_change <- co2 %>%
   filter(year %in% c(1990, 2020)) %>%
   select(code, year, co2_pc) %>%
   pivot_wider(names_from = year, values_from = co2_pc,
               names_prefix = "co2_") %>%
   mutate(co2_change = co2_2020 - co2_1990) %>%
   left_join(country_codes, by = "code")
 
 change3 <- change2 %>% left_join(co2_change, by = "country")
 model3 <- lm(life_change ~ pm25_change + temp_change + co2_change,
              data = change3)
 summary(model3)
 change3[c(169,190),c("country","pm25_change","life_change")]
 model3b<-lm(life_change~pm25_change+temp_change+co2_change,
             data=change3[-c(169,190),])
 summary(model3b)
 ggsave("plot1_temp_trend.png", p1, width = 8, height = 5)
 ggsave("plot2_pm25_trend.png", p2, width = 8, height = 5)
 ggsave("plot3_temp_vs_pm25.png", p3, width = 8, height = 5)
 
 getwd()
   list.files(pattern=".png")
 
 