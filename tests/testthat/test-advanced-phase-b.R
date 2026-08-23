test_that("ordered MCA preserves ordered levels and backend geometry", {
  skip_if_not_installed("MCAvariants")
  set.seed(401); lev<-c("never","sometimes","often")
  d<-data.frame(a=ordered(sample(lev,90,TRUE),lev),b=ordered(sample(lev,90,TRUE),lev),c=ordered(sample(lev,90,TRUE),lev))
  z<-mca_ordered(d,nd=2)
  expect_s3_class(z,"agri_mca_ordered"); expect_equal(ncol(z$individuals$coord),2); expect_equal(nrow(z$categories$coord),9)
  expect_equal(rownames(z$categories$coord)[1:3],paste("a",lev,sep=":")); expect_true(all(is.finite(z$inertia$percent)))
  bad<-d; bad$c<-factor(as.character(bad$c),levels=lev); expect_error(mca_ordered(bad,active=c("a","b","c")),"requires every active variable")
})

test_that("between-class MCA agrees with GDAtools ratio", {
  skip_if_not_installed("GDAtools")
  set.seed(402);d<-data.frame(g=factor(sample(c("N","S","C"),140,TRUE)),a=factor(sample(letters[1:3],140,TRUE)),b=factor(sample(c("x","y"),140,TRUE)),c=factor(sample(c("u","v","w"),140,TRUE)))
  z<-mca_between(d,c("a","b","c"),"g"); ref<-GDAtools::bcMCA(d[c("a","b","c")],class=d$g)
  expect_s3_class(z,"agri_mca_between"); expect_equal(z$between_ratio,as.numeric(ref$ratio),tolerance=1e-12); expect_equal(z$group_coord,as.matrix(ref$row$coord),tolerance=1e-12)
})

test_that("replicate design wraps survey backend", {
  skip_if_not_installed("survey")
  d<-data.frame(y=1:12,w=1);des<-form_design(d,weights="w");z<-form_replicate_design(des,type="bootstrap",replicates=12)
  expect_s3_class(z,"agri_form_design");expect_s3_class(z$survey_design,"svyrep.design");expect_equal(nrow(z$data),12);expect_equal(z$metadata$replicate_design$type,"bootstrap")
})

test_that("sparse category handling never collapses without mapping", {
  d<-data.frame(irrig=factor(c(rep("drip",10),rep("rainfed",8),"other")))
  z<-form_sparse_categories(d,min_n=3);expect_s3_class(z,"agri_sparse_categories");expect_equal(z$flagged$category,"other");expect_equal(levels(z$data$data$irrig),levels(d$irrig))
  expect_error(form_sparse_categories(d,action="collapse",min_n=3),"mapping")
  z2<-form_sparse_categories(d,action="collapse",mapping=list(irrig=c(other="rainfed")),min_n=3);expect_false("other"%in%levels(z2$data$data$irrig));expect_equal(sum(z2$data$data$irrig=="rainfed"),9)
})

test_that("schema diff reports variable, type and level changes", {
  a<-data.frame(irrig=factor(c("drip","rainfed")),yield=1:2,old=c("a","b"))
  b<-data.frame(irrig=factor(c("drip","sprinkler")),yield=as.character(1:2),new_item=c("yes","no"))
  z<-form_schema_diff(a,b);expect_s3_class(z,"agri_schema_diff");expect_equal(z$added_variables,"new_item");expect_equal(z$removed_variables,"old")
  expect_true("yield"%in%z$type_changes$variable);expect_true(any(z$level_changes$level=="sprinkler"));expect_true(any(z$level_changes$level=="rainfed"))
})
