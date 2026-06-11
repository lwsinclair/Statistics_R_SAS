/* MLR_HOUSEPRICE_Q2_Alex.sas — adapted for Jenner (inline mock data)
   Original: U:\Houseprice\{train,test}.csv replaced with DATALINES samples */

/* Mock house price training data (20 rows sampled from the Ames Housing dataset structure) */
data train_raw;
  infile datalines dsd;
  input Id SalePrice GrLivArea Neighborhood :$20. LotArea FullBath HalfBath
        BedroomAbvGr YearRemodAdd BldgType :$8. CentralAir :$1.
        PoolArea GarageCars;
  datalines;
1,208500,1710,CollgCr,8450,2,1,3,2003,1Fam,Y,0,2
2,181500,1262,Veenker,9600,2,0,3,1976,1Fam,Y,0,2
3,223500,1786,CollgCr,11250,2,1,3,2002,1Fam,Y,0,2
4,140000,1717,Crawfor,9550,1,0,3,1970,2fmCon,Y,0,3
5,250000,2198,NoRidge,14260,2,1,4,2000,1Fam,Y,0,3
6,143000,1362,Mitchel,14115,1,1,1,1995,1Fam,Y,0,2
7,307000,1694,Somerst,10084,2,1,4,2004,1Fam,Y,0,2
8,200000,2090,NWAmes,10382,2,1,4,1973,1Fam,Y,0,2
9,129900,1774,OldTown,6120,2,0,3,1950,Duplex,Y,0,2
10,118000,1077,BrkSide,9762,1,0,3,1965,1Fam,N,0,1
11,129500,1040,Sawyer,5005,1,0,2,1964,1Fam,Y,0,1
12,345000,2324,NridgHt,11241,3,1,4,2005,1Fam,Y,0,2
13,144000,912,NAmes,13830,1,0,2,1962,1Fam,Y,0,2
14,279500,1494,SawyerW,9978,2,1,3,1989,1Fam,Y,0,2
15,157000,1253,IDOTRR,5000,1,1,2,1960,1Fam,Y,0,2
16,132000,854,MeadowV,10000,1,0,2,1978,1Fam,Y,0,2
17,149000,1004,Edwards,14115,1,0,3,1997,1Fam,Y,0,2
18,90000,1296,Timber,7326,1,0,2,1998,1Fam,Y,0,2
19,159000,1114,Gilbert,10435,1,1,3,1997,1Fam,Y,0,2
20,139000,1339,StoneBr,11750,1,0,2,1998,1Fam,Y,0,2
;
run;

/* Mock house price test data */
data test_raw;
  infile datalines dsd;
  input Id GrLivArea Neighborhood :$20. LotArea FullBath HalfBath
        BedroomAbvGr YearRemodAdd BldgType :$8. CentralAir :$1.
        PoolArea GarageCars;
  datalines;
1461,896,CollgCr,11622,1,0,2,1953,1Fam,Y,0,0
1462,1329,Veenker,14267,2,1,3,1983,1Fam,N,0,1
1463,1629,Crawfor,11160,2,0,3,1997,1Fam,Y,0,1
1464,1604,NoRidge,13830,1,0,3,2001,1Fam,Y,0,1
1465,1280,Mitchel,9978,2,1,3,1980,1Fam,Y,0,2
;
run;

/*
Variable selection techniques:
Based on personal knowledge, we selected 10 variables that we thought would
impact the price of a house. First, creating two new columns, Total_Bath and Pool_yn.
*/
data train;
  set train_raw;
  Total_Bath = FullBath + HalfBath;
run;
data test;
  set test_raw;
  Total_Bath = FullBath + HalfBath;
run;

/*
Formatting variables: encode Neighborhood as ordinal, convert CentralAir and
BldgType to numeric, handle missing GarageCars.
*/
proc sql;
  create table house_price_train as
    select Id, SalePrice, GrLivArea, Neighborhood, LotArea, Total_Bath,
           BedroomAbvGr, YearRemodAdd, BldgType, CentralAir,
        case when PoolArea = 0 then 0 else 1 end as Pool_yn,
        case when GarageCars is missing then 0 else GarageCars end as GarageCars,
        case when Neighborhood ='CollgCr' then 25
        when Neighborhood ='Veenker' then 24
        when Neighborhood ='Crawfor' then 23
        when Neighborhood ='NoRidge' then 22
        when Neighborhood ='Mitchel' then 21
        when Neighborhood ='Somerst' then 20
        when Neighborhood ='NWAmes' then 19
        when Neighborhood ='OldTown' then 18
        when Neighborhood ='BrkSide' then 17
        when Neighborhood ='Sawyer' then 16
        when Neighborhood ='NridgHt' then 15
        when Neighborhood ='NAmes' then 14
        when Neighborhood ='SawyerW' then 13
        when Neighborhood ='IDOTRR' then 12
        when Neighborhood ='MeadowV' then 11
        when Neighborhood ='Edwards' then 10
        when Neighborhood ='Timber' then 9
        when Neighborhood ='Gilbert' then 8
        when Neighborhood ='StoneBr' then 7
        when Neighborhood ='ClearCr' then 6
        when Neighborhood ='NPkVill' then 5
        when Neighborhood ='Blmngtn' then 4
        when Neighborhood ='BrDale' then 3
        when Neighborhood ='SWISU' then 2
        when Neighborhood ='Blueste' then 1
        else 0 end as Neighborhood_num,
        case when CentralAir = 'Y' then 1 else 0 end as CentralAir_YN,
        case when BldgType = '1Fam' then 1
        when BldgType = '2fmCon' then 2
        when BldgType = 'Duplex' then 3
        when BldgType = 'TwnhsE' then 4
        when BldgType = 'Twnhs' then 5
        else 0 end as BldgType_num
    from train;
quit;

proc sql;
  create table house_price_test as
    select Id, GrLivArea, Neighborhood, LotArea, Total_Bath,
           BedroomAbvGr, YearRemodAdd, BldgType, CentralAir,
        case when PoolArea = 0 then 0 else 1 end as Pool_yn,
        case when GarageCars is missing then 0 else GarageCars end as GarageCars,
        case when Neighborhood ='CollgCr' then 25
        when Neighborhood ='Veenker' then 24
        when Neighborhood ='Crawfor' then 23
        when Neighborhood ='NoRidge' then 22
        when Neighborhood ='Mitchel' then 21
        when Neighborhood ='Somerst' then 20
        when Neighborhood ='NWAmes' then 19
        when Neighborhood ='OldTown' then 18
        when Neighborhood ='BrkSide' then 17
        when Neighborhood ='Sawyer' then 16
        when Neighborhood ='NridgHt' then 15
        when Neighborhood ='NAmes' then 14
        when Neighborhood ='SawyerW' then 13
        when Neighborhood ='IDOTRR' then 12
        when Neighborhood ='MeadowV' then 11
        when Neighborhood ='Edwards' then 10
        when Neighborhood ='Timber' then 9
        when Neighborhood ='Gilbert' then 8
        when Neighborhood ='StoneBr' then 7
        when Neighborhood ='ClearCr' then 6
        when Neighborhood ='NPkVill' then 5
        when Neighborhood ='Blmngtn' then 4
        when Neighborhood ='BrDale' then 3
        when Neighborhood ='SWISU' then 2
        when Neighborhood ='Blueste' then 1
        else 0 end as Neighborhood_num,
        case when CentralAir = 'Y' then 1 else 0 end as CentralAir_YN,
        case when BldgType = '1Fam' then 1
        when BldgType = '2fmCon' then 2
        when BldgType = 'Duplex' then 3
        when BldgType = 'TwnhsE' then 4
        when BldgType = 'Twnhs' then 5
        else 0 end as BldgType_num
    from test;
quit;

/*Log transforming variables and adding them to each data set*/
data loghouseprice;
  set house_price_train;
  logSalePrice = log(SalePrice);
  logGrLivArea = log(GrLivArea);
  logLotArea   = log(LotArea);
run;
data loghousepricetest;
  set house_price_test;
  logGrLivArea = log(GrLivArea);
  logLotArea   = log(LotArea);
run;

/* Below is the stepwise selection model */
proc glmselect data = loghouseprice;
model logSalePrice = logGrLivArea Neighborhood_num logLotArea Total_Bath
                     BedroomAbvGr GarageCars YearRemodAdd BldgType_num /
  selection = stepwise (choose = bic stop = bic);
run;

/* Post selection: actual regression model */
proc reg data = loghouseprice;
model logSalePrice = logGrLivArea Neighborhood_num logLotArea Total_Bath
                     BedroomAbvGr GarageCars YearRemodAdd;
run;
quit;
