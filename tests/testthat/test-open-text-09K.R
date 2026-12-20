text_fixture_09K <- function() data.frame(text=c('solo solo agua','solo adubo','agua irrigacao','irrigacao agua','adubo solo','agua chuva',NA,' ','...'),group=c('A','A','B','B','A','B','A','B','B'),stringsAsFactors=FALSE)
test_that('text audit partitions input and preserves source', {
  skip_if_not_installed('quanteda'); d<-text_fixture_09K(); before<-d
  x<-form_text(d,'text',min_docfreq=1,min_termfreq=1)
  expect_identical(d,before); expect_equal(sum(x$audit$n),nrow(d)); expect_equal(x$rows,1:6); expect_equal(nrow(x$dfm),6)
})
test_that('protected responses are not tokenized', {
  skip_if_not_installed('quanteda'); d<-text_fixture_09K(); x<-form_data(d)
  x$missing_map<-matrix(NA_character_,nrow(d),ncol(d),dimnames=list(rownames(d),names(d)))
  x$missing_map[1,'text']<-'not_applicable'; z<-form_text(x,'text',min_docfreq=1,min_termfreq=1)
  expect_false(1L%in%z$rows); expect_equal(z$audit$n[z$audit$status=='protected'],1)
})
test_that('counts, document prevalence, TF-IDF and cooccurrence match hand calculation', {
  skip_if_not_installed('quanteda'); d<-text_fixture_09K(); x<-form_text(d,'text',min_docfreq=1,min_termfreq=1)
  s<-form_text_summary(x,min_cooccur=1); a<-s$terms[s$terms$term=='solo',]
  expect_equal(a$frequency,4);expect_equal(a$documents,3);expect_equal(a$document_prop,0.5);expect_equal(a$mean_tfidf,4*log10(2)/6)
  e<-s$edges[(s$edges$from=='solo'&s$edges$to=='adubo')|(s$edges$to=='solo'&s$edges$from=='adubo'),]
  expect_equal(e$documents,2);expect_equal(e$jaccard,2/3)
})
test_that('explicit n-grams and custom token removal behave separately', {
  skip_if_not_installed('quanteda'); d<-data.frame(text=c('solo agua','solo agua'))
  x<-form_text(d,'text',ngrams=2);expect_equal(ncol(x$dfm),1);expect_true('solo_agua'%in%colnames(x$dfm))
  expect_error(form_text(d,'text',ngrams=2,stopwords=TRUE),'unigrams'); expect_error(form_text(d,'text',remove_terms=c('solo','agua')),'No features')
})
test_that('lexical CA aggregates tokens and not respondent counts', {
  skip_if_not_installed('quanteda'); d<-text_fixture_09K(); x<-form_text(d,'text',min_docfreq=1,min_termfreq=1)
  z<-form_text_ca(x,d$group,min_group=2);expect_equal(sum(z$groups$tokens),sum(x$dfm));expect_equal(sum(z$groups$documents),6);expect_equal(z$fit$rank,1)
  expect_error(form_text_ca(x,d$group,min_group=4),'min_group');expect_error(form_text_ca(x,d$group[-1],min_group=2),'aligned')
})
test_that('clustering returns aligned assignments and protects individual tables', {
  skip_if_not_installed('quanteda'); d<-text_fixture_09K();x<-form_text(d,'text',min_docfreq=1,min_termfreq=1);z<-form_text_cluster(x,k=2)
  expect_equal(sum(z$sizes$documents),6);expect_identical(z$assignments$row,x$rows);expect_false('text_assignments'%in%names(form_table(z)$raw));expect_true('text_assignments'%in%names(form_table(z,include_individuals=TRUE)$raw));expect_error(form_text_cluster(x,max_mb=1e-6),'max_mb')
})
test_that('group and design safeguards are explicit', {
  skip_if_not_installed('quanteda');d<-text_fixture_09K();expect_error(form_text(form_data(d,design=list(weights='w')),'text'),'unweighted')
  x<-form_text(d,'text',min_docfreq=1,min_termfreq=1); d$group[1]<-NA;expect_error(form_text_ca(x,d$group,min_group=2),'complete groups')
})
test_that('LDA probabilities and private table contract', {
  skip_if_not_installed('quanteda');skip_if_not_installed('topicmodels'); d<-text_fixture_09K();d<-d[rep(1:6,8),];x<-form_text(d,'text',min_docfreq=1,min_termfreq=1)
  set.seed(77);old<-.Random.seed; z<-form_text_topics(x,k=2,group=d$group,min_group=2,seed=22)
  expect_identical(.Random.seed,old);expect_equal(rowSums(z$theta),rep(1,nrow(x$dfm)),ignore_attr=TRUE,tolerance=1e-6);expect_equal(sum(z$prevalence$mean_proportion),1,tolerance=1e-6);expect_false('text_topic_individuals'%in%names(form_table(z)$raw))
})
test_that('STM group prevalence preserves document order and normalized probabilities', {
  skip_if_not_installed('quanteda');skip_if_not_installed('stm'); d<-text_fixture_09K();d<-d[rep(1:6,10),];x<-form_text(d,'text',min_docfreq=1,min_termfreq=1)
  z<-form_text_topics(x,k=2,engine='stm',group=d$group,min_group=2,seed=22);expect_equal(rowSums(z$theta),rep(1,nrow(x$dfm)),ignore_attr=TRUE,tolerance=1e-6);expect_true(z$metadata$group_prevalence);expect_equal(nrow(z$groups),4)
})
test_that('aggregate plots and bilingual tables are available', {
  skip_if_not_installed('quanteda');skip_if_not_installed('ggplot2'); d<-text_fixture_09K();x<-form_text(d,'text',min_docfreq=1,min_termfreq=1);s<-form_text_summary(x,min_cooccur=1)
  expect_s3_class(form_plot_text(s),'ggplot');expect_s3_class(form_plot_text(s,'network'),'ggplot');expect_true('text_terms'%in%names(form_table(s,language='pt-BR')$raw));expect_match(interpret(s,language='pt-BR'),'documentos')
})
