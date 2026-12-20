test_that("assoc_effect adds ordinal and directional measures without changing core effect", {
  skip_if_not_installed("DescTools")
  lev<-c("low","medium","high");d<-data.frame(a=ordered(rep(lev,each=20),levels=lev),b=ordered(rep(c("low","medium","high","medium","high","high"),each=10),levels=lev))
  tb<-assoc_table(d,"a","b"); z<-assoc_effect(tb,B=0)
  expect_true(!is.null(z$ordinal_measures));expect_true("Goodman Kruskal Gamma"%in%rownames(z$ordinal_measures));expect_true(!is.null(z$directional_measures));expect_equal(z$cramers_v,agriFormFlow:::.aff_cramerv(tb$table),tolerance=1e-12)
})

test_that("native CA and MCA stability include bootstrap regions", {
  set.seed(501);tab<-matrix(c(30,12,8,10,28,12,7,13,30),3,byrow=TRUE,dimnames=list(paste0("r",1:3),paste0("c",1:3)))
  z<-ca_stability(tab,B=30,backend="native",seed=1);expect_true(!is.null(z$row_regions));expect_equal(nrow(z$row_regions),3);expect_true(all(z$row_regions$axis1>=0,na.rm=TRUE))
  skip_if_not_installed("ca");d<-data.frame(a=factor(sample(letters[1:3],90,TRUE)),b=factor(sample(c("x","y","z"),90,TRUE)),c=factor(sample(c("u","v","w"),90,TRUE)))
  m<-mca_fit(d,method="indicator",nd=2);ms<-mca_stability(m,B=20,backend="native",seed=2);expect_true(!is.null(ms$regions));expect_equal(nrow(ms$regions),nrow(m$categories$coord));expect_true(ms$successful>0)
})

test_that("Likert matrix blocks summarize items and blocks", {
  lev<-c("never","sometimes","often");d<-data.frame(soil1=ordered(c("never","sometimes","often","often"),lev),soil2=ordered(c("sometimes","sometimes","often","never"),lev),water1=ordered(c("often","sometimes","never","often"),lev))
  z<-form_likert(d,list(Soil=c("soil1","soil2"),Water="water1"))
  expect_s3_class(z,"agri_likert");expect_equal(sort(z$items),sort(names(d)));expect_equal(z$block_summary$block,c("Soil","Water"));expect_true(all(abs(aggregate(proportion~block,z$block_distribution,sum)$proportion-1)<1e-12))
})

test_that("capabilities expose new optional connector and advanced backends", {
  z<-form_capabilities();expect_true(all(c("MCAvariants","MRCV","robotoolbox","limonaid")%in%z$backend));expect_true(all(c("ordered MCA","multiple-response inference","KoboToolbox","LimeSurvey")%in%z$feature))
})

test_that("new result classes have deterministic interpretations", {
  skip_if_not_installed("vcdExtra");skip_if_not_installed("DescTools")
  set.seed(502);d<-data.frame(x=factor(sample(c("yes","no"),100,TRUE)),y=factor(sample(c("yes","no"),100,TRUE)),s=factor(sample(c("N","S"),100,TRUE)))
  st<-assoc_stratified(d,"x","y","s");expect_true(length(interpret(st))>=2)
  p<-assoc_paired(matrix(c(20,5,3,22),2));expect_true(grepl("paired",tolower(paste(interpret(p),collapse=" "))))
  sp<-form_sparse_categories(data.frame(a=factor(c(rep("common",10),"rare"))),min_n=2);expect_true(grepl("flagged",paste(interpret(sp),collapse=" ")))
})

test_that("form_report appends advanced analyses and MCA description", {
  skip_if_not_installed("ca");skip_if_not_installed("DescTools");skip_if_not_installed("coin")
  set.seed(503);lev<-c("low","medium","high");d<-data.frame(a=ordered(sample(lev,70,TRUE),lev),b=ordered(sample(lev,70,TRUE),lev),c=factor(sample(c("yes","no"),70,TRUE)))
  extra<-assoc_ordinal(d,"a","b");f<-tempfile(fileext=".md");form_report(d,f,format="md",variables=c("a","b","c"),mca_method="indicator",effect_B=0,plots=FALSE,extras=list("Ordinal association"=extra));txt<-paste(readLines(f,warn=FALSE),collapse="\n")
  expect_match(txt,"Advanced categorical analyses");expect_match(txt,"Ordinal association");expect_match(txt,"MCA dimension description")
})

test_that("advanced Shiny workflow still constructs without launching", {
  skip_if_not_installed("shiny")
  d<-data.frame(a=factor(c("x","y","x")),b=factor(c("m","n","m")),c=factor(c("N","S","N")))
  app<-run_form_app(d,launch=FALSE);expect_s3_class(app,"shiny.appobj")
})
