# Open-ended responses: document is one applicable nonempty response, not a token.
#' Prepare a sparse document-feature matrix from open responses
#' @param data Data frame or metadata-aware form.
#' @param text One character response column.
#' @param language Token stopword language, pt or en.
#' @param stopwords Remove language stopwords explicitly (default FALSE).
#' @param remove_terms Additional literal tokens to remove.
#' @param ngrams Positive integer n-gram size. N-grams use the retained token sequence
#'  after punctuation removal and can cross punctuation; token removal is limited to
#'  unigrams.
#' @param min_docfreq Minimum number of documents containing a feature.
#' @param min_termfreq Minimum total token count.
#' @return An agri_text object containing a sparse count matrix, aggregate audit and
#'  retained row positions. Treat it as potentially identifying.
#' @details No raw response text is returned. Token counts, row positions and model
#'  objects may still reveal the original text or identities; they are not anonymized.
#'  Protected, missing, blank and empty-after-processing rows are counted separately.
#'  Accents are preserved; URLs, punctuation and symbols are removed; numbers are kept.
#'  Review sensitive content before sharing any outputs. No stemming or translation is
#'  performed. Survey weights are not used.
#' @export
#' @examples
#' set.seed(42)
#' topics <- list(
#'   c("soil", "fertility", "lime", "organic", "matter"),
#'   c("water", "irrigation", "drought", "rain", "well"),
#'   c("credit", "market", "price", "cooperative", "transport"))
#' d <- data.frame(
#'   region = factor(rep(c("dry", "humid"), each = 30)),
#'   response = vapply(1:60, function(i) {
#'     tp <- topics[[sample(3, 1)]]
#'     paste(sample(tp, 6, TRUE), collapse = " ")
#'   }, character(1)))
#'
#' if (requireNamespace("quanteda", quietly = TRUE)) {
#'   # Example 1: sparse document-feature matrix from open responses
#'   x <- form_text(d, "response", language = "en",
#'                  min_docfreq = 2, min_termfreq = 2)
#'   x
#'   # Example 2: bigrams
#'   form_text(d, "response", language = "en", ngrams = 2,
#'             min_docfreq = 2, min_termfreq = 2)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_text <- function(data,text,language=c('pt','en'),stopwords=FALSE,remove_terms=character(),ngrams=1L,min_docfreq=2L,min_termfreq=2L) {
  .aff_require('quanteda','open response analysis'); .aff_require('Matrix','sparse text analysis')
  language<-match.arg(language); ngrams<-.aff_ca_resample_int(ngrams,'ngrams'); min_docfreq<-.aff_ca_resample_int(min_docfreq,'min_docfreq'); min_termfreq<-.aff_ca_resample_int(min_termfreq,'min_termfreq')
  if(!is.logical(stopwords)||length(stopwords)!=1L||is.na(stopwords)||!is.character(remove_terms)||anyNA(remove_terms)||any(!nzchar(remove_terms))) .aff_abort('Invalid stopword options.')
  if(ngrams>1L&&(stopwords||length(remove_terms))) .aff_abort('Use unigrams for token removal, to avoid artificial adjacency.')
  x<-.aff_form(data); if(!is.null(x$design)) .aff_abort('Text analysis is unweighted; explicitly define an unweighted substantive domain before analysis.'); d<-x$data; .aff_quality_columns(d,text,'text'); if(length(text)!=1L||!is.character(d[[text]])||!nrow(d)) .aff_abort('One nonempty character response column required.')
  p<-.aff_mi_protected(x)[,text]; z<-d[[text]]; missing<-!p&is.na(z); blank<-!p&!is.na(z)&!nzchar(trimws(z)); ids<-which(!p&!missing&!blank)
  if(!length(ids)) .aff_abort('No applicable nonblank responses.')
  tok<-quanteda::tokens(stats::setNames(enc2utf8(z[ids]),paste0('doc',seq_along(ids))),remove_punct=TRUE,remove_symbols=TRUE,remove_url=TRUE)
  tok<-quanteda::tokens_tolower(tok)
  remove<-unique(c(if(stopwords) quanteda::stopwords(language) else character(),tolower(remove_terms)))
  if(length(remove)) tok<-quanteda::tokens_remove(tok,pattern=remove,valuetype='fixed')
  if(ngrams>1L) tok<-quanteda::tokens_ngrams(tok,n=ngrams)
  mat<-quanteda::dfm(tok); mat<-quanteda::dfm_trim(mat,min_docfreq=min_docfreq,min_termfreq=min_termfreq)
  keep<-Matrix::rowSums(.aff_text_matrix(mat))>0
  if(!any(keep)||!ncol(mat)) .aff_abort('No features remain after processing; review thresholds.')
  mat<-mat[keep,,drop=FALSE]
  audit<-data.frame(status=c('protected','missing','blank','empty_after_processing','retained'),n=as.integer(c(sum(p),sum(missing),sum(blank),sum(!keep),sum(keep))))
  structure(list(dfm=mat,rows=unname(ids[keep]),n_input=nrow(d),audit=audit,metadata=list(text=text,language=language,stopwords=stopwords,custom_removed=length(remove_terms),ngrams=ngrams,min_docfreq=min_docfreq,min_termfreq=min_termfreq,weighted=FALSE)),class='agri_text')
}
.aff_text_matrix <- function(m) methods::as(m, 'dgCMatrix')
.aff_text_check <- function(x) {if(!inherits(x,'agri_text')) .aff_abort('Expected form_text result.'); invisible(NULL)}
.aff_text_group <- function(x,group,min_group) {
  min_group<-.aff_ca_resample_int(min_group,'min_group'); if(length(group)!=x$n_input||!(is.character(group)||is.factor(group)||is.logical(group))) .aff_abort('Group must be a categorical vector aligned to the original rows.')
  g<-as.character(group[x$rows]); if(anyNA(g)||any(!nzchar(g))||any(table(g)<min_group)||length(unique(g))<2L) .aff_abort('At least two complete groups meeting min_group are required among retained documents.')
  factor(g,levels=sort(unique(g)))
}
#' Summarize term frequencies and document cooccurrences
#' @param x A form_text result.
#' @param top_n Number of features used in the summary and cooccurrence network.
#' @param min_cooccur Minimum number of shared documents per edge.
#' @return An agri_text_summary with term counts, document frequency, mean TF-IDF and
#'  edges (document presence, not a window).
#' @details TF-IDF uses quanteda defaults, count TF and log10 inverse document
#'  frequency. Jaccard is shared documents divided by union. Terms and edges may
#'  disclose sensitive information. No significance tests are made.
#' @export
#' @examples
#' set.seed(42)
#' topics <- list(
#'   c("soil", "fertility", "lime", "organic", "matter"),
#'   c("water", "irrigation", "drought", "rain", "well"),
#'   c("credit", "market", "price", "cooperative", "transport"))
#' d <- data.frame(
#'   region = factor(rep(c("dry", "humid"), each = 30)),
#'   response = vapply(1:60, function(i) {
#'     tp <- topics[[sample(3, 1)]]
#'     paste(sample(tp, 6, TRUE), collapse = " ")
#'   }, character(1)))
#'
#' if (requireNamespace("quanteda", quietly = TRUE)) {
#'   x <- form_text(d, "response", language = "en",
#'                  min_docfreq = 2, min_termfreq = 2)
#'   # Example 1: term frequencies and cooccurrences
#'   form_text_summary(x, top_n = 10, min_cooccur = 2)
#'   # Example 2: top five terms
#'   form_text_summary(x, top_n = 5, min_cooccur = 3)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_text_summary <- function(x,top_n=30L,min_cooccur=2L) {
  .aff_text_check(x); top_n<-.aff_ca_resample_int(top_n,'top_n'); min_cooccur<-.aff_ca_resample_int(min_cooccur,'min_cooccur'); if(top_n>1000L) .aff_abort('Use top_n <= 1000 to bound dense network memory.')
  m<-x$dfm; freq<-as.numeric(Matrix::colSums(.aff_text_matrix(m))); doc<-as.numeric(Matrix::colSums(.aff_text_matrix(m)>0)); terms<-colnames(m)
  tfidf<-quanteda::dfm_tfidf(m,scheme_tf='count',scheme_df='inverse',base=10)
  ord<-utils::head(order(-freq,terms),top_n)
  tab<-data.frame(term=terms[ord],frequency=freq[ord],documents=doc[ord],document_prop=doc[ord]/nrow(m),mean_tfidf=as.numeric(Matrix::colSums(.aff_text_matrix(tfidf)))[ord]/nrow(m))
  b<-.aff_text_matrix(m[,ord,drop=FALSE])>0; co<-as.matrix(Matrix::crossprod(b*1)); idx<-which(upper.tri(co)&co>=min_cooccur,arr.ind=TRUE)
  edges<-data.frame(from=tab$term[idx[,1]],to=tab$term[idx[,2]],documents=co[idx],jaccard=co[idx]/(diag(co)[idx[,1]]+diag(co)[idx[,2]]-co[idx]))
  structure(list(terms=tab,edges=edges,audit=x$audit,metadata=c(x$metadata,list(top_n=top_n,min_cooccur=min_cooccur,n_documents=nrow(m),n_features=ncol(m)))),class='agri_text_summary')
}
#' Explore lexical correspondence between respondent groups
#' @param x A form_text result.
#' @param group Categorical vector aligned to original rows; mask protected group values
#'  before supplying it.
#' @param min_group Minimum retained documents per group.
#' @param nd Number of CA axes.
#' @param max_mb Maximum approximate dense group-feature table storage in MiB (not peak
#'  memory).
#' @return An agri_text_ca object with descriptive CA, group counts and metadata.
#' @details Uses aggregate token counts, not independent respondents. No chi-square
#'  p-values or bootstrap inference for tokens. Long responses contribute more tokens.
#' @export
#' @examples
#' set.seed(42)
#' topics <- list(
#'   c("soil", "fertility", "lime", "organic", "matter"),
#'   c("water", "irrigation", "drought", "rain", "well"),
#'   c("credit", "market", "price", "cooperative", "transport"))
#' d <- data.frame(
#'   region = factor(rep(c("dry", "humid"), each = 30)),
#'   response = vapply(1:60, function(i) {
#'     tp <- topics[[sample(3, 1)]]
#'     paste(sample(tp, 6, TRUE), collapse = " ")
#'   }, character(1)))
#'
#' if (requireNamespace("quanteda", quietly = TRUE)) {
#'   x <- form_text(d, "response", language = "en",
#'                  min_docfreq = 2, min_termfreq = 2)
#'   # Example 1: lexical correspondence between regions
#'   form_text_ca(x, d$region, min_group = 5)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_text_ca <- function(x,group,min_group=5L,nd=2L,max_mb=128) {
  .aff_text_check(x); g<-.aff_text_group(x,group,min_group)
  if(!is.numeric(max_mb)||length(max_mb)!=1L||!is.finite(max_mb)||max_mb<=0||8*as.double(nlevels(g))*ncol(x$dfm)>max_mb*1024^2) .aff_abort('Dense lexical table exceeds max_mb or limit is invalid.')
  a<-Matrix::sparseMatrix(i=as.integer(g),j=seq_along(g),x=1,dims=c(nlevels(g),length(g)),dimnames=list(levels(g),rownames(x$dfm)))
  tab<-as.matrix(a%*%.aff_text_matrix(x$dfm)); dimnames(tab)<-list(levels(g),colnames(x$dfm))
  fit<-ca_fit(tab,nd=nd,backend='native')
  structure(list(fit=fit,groups=data.frame(group=levels(g),documents=as.integer(table(g)),tokens=rowSums(tab)),metadata=c(x$metadata,list(scope='descriptive token-count CA; no independent-token inference'))),class='agri_text_ca')
}
#' Cluster documents using cosine distance and average linkage
#' @param x A form_text result.
#' @param k Number of clusters.
#' @param max_mb Maximum approximate dense pairwise matrix storage in MiB.
#' @return An agri_text_cluster object with cluster sizes and private row assignments.
#' @details Uses count TF-IDF; documents with zero TF-IDF are rejected. No automatic
#'  cluster naming or validation of true classes.
#' @export
#' @examples
#' set.seed(42)
#' topics <- list(
#'   c("soil", "fertility", "lime", "organic", "matter"),
#'   c("water", "irrigation", "drought", "rain", "well"),
#'   c("credit", "market", "price", "cooperative", "transport"))
#' d <- data.frame(
#'   region = factor(rep(c("dry", "humid"), each = 30)),
#'   response = vapply(1:60, function(i) {
#'     tp <- topics[[sample(3, 1)]]
#'     paste(sample(tp, 6, TRUE), collapse = " ")
#'   }, character(1)))
#'
#' if (requireNamespace("quanteda", quietly = TRUE)) {
#'   x <- form_text(d, "response", language = "en",
#'                  min_docfreq = 2, min_termfreq = 2)
#'   # Example 1: cosine-distance document clusters
#'   form_text_cluster(x, k = 3)
#'   # Example 2: two clusters
#'   form_text_cluster(x, k = 2)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_text_cluster <- function(x,k=2L,max_mb=128) {
  .aff_text_check(x); k<-.aff_ca_resample_int(k,'k',2L); n<-nrow(x$dfm)
  if(k>=n||!is.numeric(max_mb)||length(max_mb)!=1L||!is.finite(max_mb)||max_mb<=0||8*as.double(n)^2>max_mb*1024^2) .aff_abort('Invalid k or pairwise matrix exceeds max_mb.')
  m<-quanteda::dfm_tfidf(x$dfm,scheme_tf='count',scheme_df='inverse',base=10); m<-.aff_text_matrix(m); norm<-sqrt(Matrix::rowSums(m^2)); if(any(norm<=0)) .aff_abort('Zero TF-IDF document; revise feature selection.')
  a<-Matrix::Diagonal(x=1/norm)%*%m; sim<-as.matrix(Matrix::tcrossprod(a)); dis<-1-sim; dis[dis<0]<-0; diag(dis)<-0
  h<-stats::hclust(stats::as.dist(dis),method='average'); cl<-stats::cutree(h,k=k)
  structure(list(sizes=data.frame(cluster=seq_len(k),documents=as.integer(table(factor(cl,levels=seq_len(k))))),assignments=data.frame(row=x$rows,cluster=unname(cl)),metadata=list(k=k,method='average linkage; cosine distance on TF-IDF')),class='agri_text_cluster')
}
#' Fit exploratory latent topics with LDA or STM
#' @param x A form_text result with unweighted counts.
#' @param k Number of topics (chosen explicitly).
#' @param engine LDA (topicmodels VEM) or STM.
#' @param group Optional categorical covariate aligned to original rows, with protected
#'  values masked; STM uses it in prevalence, LDA only for descriptive summaries.
#' @param min_group Minimum retained documents per group.
#' @param top_n Number of terms per topic.
#' @param seed Nonnegative integer random seed.
#' @return An agri_text_topics result with top terms, topic prevalence, optional group
#'  summaries and private engine fit.
#' @details No automatic topic selection, causal claim or inferential group comparison.
#'  Inspect engine convergence and sensitivity to initialization and vocabulary. Group
#'  means are descriptive, not estimateEffect inference. Topic labels are not generated
#'  automatically.
#' @export
#' @examples
#' set.seed(42)
#' topics <- list(
#'   c("soil", "fertility", "lime", "organic", "matter"),
#'   c("water", "irrigation", "drought", "rain", "well"),
#'   c("credit", "market", "price", "cooperative", "transport"))
#' d <- data.frame(
#'   region = factor(rep(c("dry", "humid"), each = 30)),
#'   response = vapply(1:60, function(i) {
#'     tp <- topics[[sample(3, 1)]]
#'     paste(sample(tp, 6, TRUE), collapse = " ")
#'   }, character(1)))
#'
#' if (requireNamespace("quanteda", quietly = TRUE) &&
#'     requireNamespace("topicmodels", quietly = TRUE)) {
#'   x <- form_text(d, "response", language = "en",
#'                  min_docfreq = 2, min_termfreq = 2)
#'   # Example 1: exploratory LDA topics
#'   form_text_topics(x, k = 3, engine = "lda", seed = 42)
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")}. Follow
#'  the prerequisites and inspect the diagnostics; some chunks require optional
#'  packages or prior chunks.
form_text_topics <- function(x,k=2L,engine=c('lda','stm'),group=NULL,min_group=5L,top_n=10L,seed=123L) {
  .aff_text_check(x); engine<-match.arg(engine); k<-.aff_ca_resample_int(k,'k',2L); top_n<-.aff_ca_resample_int(top_n,'top_n'); seed<-.aff_ca_resample_int(seed,'seed',0L)
  if(k>=min(dim(x$dfm))) .aff_abort('k must be smaller than retained documents and features.')
  g<-if(!is.null(group)) .aff_text_group(x,group,min_group) else NULL
  if(engine=='lda') {
    .aff_require('topicmodels','LDA'); dtm<-quanteda::convert(x$dfm,to='topicmodels')
    fit<-.aff_ca_with_seed(seed,function() topicmodels::LDA(dtm,k=k,method='VEM',control=list(seed=seed)))
    post<-topicmodels::posterior(fit); theta<-post$topics; beta<-post$terms
  } else {
    .aff_require('stm','structural topic model'); meta<-if(!is.null(g)) data.frame(group=g) else NULL
    native<-quanteda::convert(x$dfm,to='stm')
    fit<-.aff_ca_with_seed(seed,function() stm::stm(documents=native$documents,vocab=native$vocab,K=k,prevalence=if(is.null(g)) NULL else ~group,data=meta,seed=seed,init.type='Random',verbose=FALSE))
    theta<-fit$theta; if(length(fit$beta$logbeta)!=1L) .aff_abort('Unexpected STM content-specific beta.')
    beta<-exp(fit$beta$logbeta[[1L]]); colnames(beta)<-fit$vocab
  }
  if(!identical(dim(theta),c(nrow(x$dfm),k))||nrow(beta)!=k||any(!is.finite(theta))||any(!is.finite(beta))||any(theta<0)||any(beta<0)||any(abs(rowSums(theta)-1)>1e-6)||any(abs(rowSums(beta)-1)>1e-6)||!setequal(colnames(beta),colnames(x$dfm))) .aff_abort('Unexpected topic probability contract.')
  if(!is.null(rownames(theta))&&!identical(rownames(theta),rownames(x$dfm))) .aff_abort('Unexpected document ordering in topic model.')
  convergence<-if(engine=='stm'&&length(fit$convergence$converged)==1L) as.logical(fit$convergence$converged) else NA
  if(isFALSE(convergence)) .aff_warn('STM reports nonconvergence; review the model before interpretation.')
  terms<-do.call(rbind,lapply(seq_len(k),function(j){o<-utils::head(order(-beta[j,],colnames(beta)),top_n);data.frame(topic=j,term=colnames(beta)[o],probability=as.numeric(beta[j,o]))}))
  groups<-if(!is.null(g)) do.call(rbind,lapply(levels(g),function(z) data.frame(group=z,topic=seq_len(k),documents=sum(g==z),mean_proportion=colMeans(theta[g==z,,drop=FALSE])))) else NULL
  structure(list(terms=terms,prevalence=data.frame(topic=seq_len(k),mean_proportion=colMeans(theta)),groups=groups,theta=theta,rows=x$rows,fit=fit,metadata=list(engine=engine,k=k,seed=seed,n_documents=nrow(theta),group_prevalence=engine=='stm'&&!is.null(g),engine_converged=convergence,scope='exploratory; convergence and stability require review')),class='agri_text_topics')
}
#' Plot aggregate text analysis results
#' @param x Text summary, lexical CA, cluster or topic result.
#' @param type Plot type: auto, frequency, network, topics, groups, clusters, or map.
#' @param language English or Brazilian Portuguese.
#' @param interactive Return a plotly widget instead of ggplot.
#' @return A ggplot or plotly object. Review labels for sensitive content before export.
#' @export
#' @examples
#' set.seed(42)
#' topics <- list(
#'   c("soil", "fertility", "lime", "organic", "matter"),
#'   c("water", "irrigation", "drought", "rain", "well"),
#'   c("credit", "market", "price", "cooperative", "transport"))
#' d <- data.frame(
#'   region = factor(rep(c("dry", "humid"), each = 30)),
#'   response = vapply(1:60, function(i) {
#'     tp <- topics[[sample(3, 1)]]
#'     paste(sample(tp, 6, TRUE), collapse = " ")
#'   }, character(1)))
#'
#' if (requireNamespace("quanteda", quietly = TRUE) &&
#'     requireNamespace("ggplot2", quietly = TRUE)) {
#'   x <- form_text(d, "response", language = "en",
#'                  min_docfreq = 2, min_termfreq = 2)
#'   s <- form_text_summary(x, top_n = 10, min_cooccur = 2)
#'   # Example 1: term frequencies
#'   form_plot_text(s, "frequency")
#'   # Example 2: cooccurrence network in Portuguese
#'   form_plot_text(s, "network", language = "pt-BR")
#'   # Example 3: lexical map by region
#'   form_plot_text(form_text_ca(x, d$region, min_group = 5), "map")
#' }
#' @seealso Worked usage in \code{vignette("v11-missing-multiselect-likert")} ,
#'  \code{vignette("v12-agronomic-case-studies")}. Follow the prerequisites and inspect
#'  the diagnostics; some chunks require optional packages or prior chunks.
form_plot_text <- function(x,type=c('auto','frequency','network','topics','groups','clusters','map'),language=c('en','pt-BR'),interactive=FALSE) {
  .aff_require('ggplot2','text plots'); type<-match.arg(type); l<-.aff_language(language); tr<-function(en,pt) .aff_tr(l,en,pt)
  if(!is.logical(interactive)||length(interactive)!=1L||is.na(interactive)) .aff_abort('interactive must be logical.')
  if(type=='auto') type<-switch(class(x)[1L],agri_text_summary='frequency',agri_text_topics='topics',agri_text_cluster='clusters',agri_text_ca='map',.aff_abort('Unsupported text result.'))
  if(type=='map'&&inherits(x,'agri_text_ca')) p<-form_plot_ca(x$fit,type='symmetric',language=l)
  else if(type=='frequency'&&inherits(x,'agri_text_summary')) {d<-x$terms; p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$frequency,y=stats::reorder(.data$term,.data$frequency)))+ggplot2::geom_col()+ggplot2::labs(x=tr('Token count','Contagem de termos'),y=NULL)}
  else if(type=='network'&&inherits(x,'agri_text_summary')) {
    d<-x$edges; if(!nrow(d)) .aff_abort('No edges meet the threshold.'); labs<-sort(unique(c(d$from,d$to))); angle<-2*pi*(seq_along(labs)-1)/length(labs); nodes<-data.frame(term=labs,x=cos(angle),y=sin(angle)); d$x<-nodes$x[match(d$from,labs)];d$y<-nodes$y[match(d$from,labs)];d$xend<-nodes$x[match(d$to,labs)];d$yend<-nodes$y[match(d$to,labs)]
    p<-ggplot2::ggplot()+ggplot2::geom_segment(data=d,ggplot2::aes(x=.data$x,y=.data$y,xend=.data$xend,yend=.data$yend,linewidth=.data$jaccard),alpha=.5)+ggplot2::geom_point(data=nodes,ggplot2::aes(x=.data$x,y=.data$y))+ggplot2::geom_text(data=nodes,ggplot2::aes(x=.data$x,y=.data$y,label=.data$term),check_overlap=TRUE,vjust=-.6)+ggplot2::coord_equal()+ggplot2::labs(x=NULL,y=NULL,linewidth='Jaccard')
  } else if(type=='topics'&&inherits(x,'agri_text_topics')) {d<-x$terms; p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$probability,y=.data$term))+ggplot2::geom_point()+ggplot2::facet_wrap(~topic,scales='free_y')+ggplot2::labs(x=tr('Term probability','Probabilidade do termo'),y=NULL)}
  else if(type=='groups'&&inherits(x,'agri_text_topics')&&!is.null(x$groups)) {d<-x$groups;p<-ggplot2::ggplot(d,ggplot2::aes(x=.data$group,y=.data$mean_proportion,colour=factor(.data$topic)))+ggplot2::geom_point()+ggplot2::labs(x=NULL,y=tr('Mean topic proportion','Propor\u00e7\u00e3o m\u00e9dia do t\u00f3pico'),colour=tr('Topic','T\u00f3pico'))}
  else if(type=='clusters'&&inherits(x,'agri_text_cluster')) {d<-x$sizes;p<-ggplot2::ggplot(d,ggplot2::aes(x=factor(.data$cluster),y=.data$documents))+ggplot2::geom_col()+ggplot2::labs(x=tr('Cluster','Grupo'),y=tr('Documents','Documentos'))}
  else .aff_abort('Plot type incompatible with text result.')
  p<-p+ggplot2::theme_bw()+ggplot2::labs(caption=tr('Exploratory text analysis; review preprocessing and privacy.','An\u00e1lise textual explorat\u00f3ria; revise o pr\u00e9-processamento e a privacidade.'))
  if(interactive) {.aff_require('plotly','interactive text plots');return(plotly::ggplotly(p))};p
}
interpret.agri_text <- function(x,...,language=c('en','pt-BR')) {
  l<-.aff_language(language); .aff_tr(l,'Only applicable retained documents contribute; review exclusions, vocabulary and privacy. Text analyses are exploratory and not survey-weighted.','Apenas documentos aplic\u00e1veis e retidos contribuem; revise exclus\u00f5es, vocabul\u00e1rio e privacidade. As an\u00e1lises textuais s\u00e3o explorat\u00f3rias e sem pesos amostrais.')
}
interpret.agri_text_summary <- interpret.agri_text
interpret.agri_text_ca <- function(x,...,language=c('en','pt-BR')) {l<-.aff_language(language);.aff_tr(l,'Lexical CA compares token profiles; repeated tokens within a response are not independent observations.','A CA lexical compara perfis de termos; ocorr\u00eancias repetidas numa resposta n\u00e3o s\u00e3o observa\u00e7\u00f5es independentes.')}
interpret.agri_text_cluster <- function(x,...,language=c('en','pt-BR')) {l<-.aff_language(language);.aff_tr(l,'Clusters describe lexical similarity conditional on vocabulary and k; they do not establish true classes.','Os grupos descrevem similaridade lexical condicionada ao vocabul\u00e1rio e a k; n\u00e3o demonstram classes verdadeiras.')}
interpret.agri_text_topics <- function(x,...,language=c('en','pt-BR')) {l<-.aff_language(language);.aff_tr(l,'Topics are model-dependent distributions; inspect convergence and stability and label them substantively. Group means are descriptive, not causal effects.','T\u00f3picos s\u00e3o distribui\u00e7\u00f5es dependentes do modelo; examine converg\u00eancia e estabilidade e atribua r\u00f3tulos substantivamente. M\u00e9dias de grupos s\u00e3o descritivas, n\u00e3o efeitos causais.')}
