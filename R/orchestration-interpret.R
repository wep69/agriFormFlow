#' Run an integrated analysis of agricultural form data
#'
#' @param data A data frame, `agri_form_data`, or `agri_form_design`.
#' @param variables Variables to include.
#' @param outcome Optional focal outcome for pairwise association analyses.
#' @param design Optional complex survey design.
#' @param mca_variables Optional active categorical variables for MCA.
#' @param mca_method MCA variant.
#' @param effect_B Bootstrap replicates for association effect-size intervals.
#' @param seed Random seed.
#' @return An `agri_form_analysis` object containing audit, plan, summaries,
#' association map, focal tests, and a compatible dimensional analysis.
#' @export
#' @examples
#' set.seed(12)
#' d <- data.frame(region=factor(sample(c("N","S","C"),60,TRUE)),
#'   adopt=factor(sample(c("yes","no"),60,TRUE)),
#'   soil=factor(sample(c("tested","not"),60,TRUE)), area=rlnorm(60))
#' form_analysis(d,outcome="adopt",effect_B=19)
#' form_analysis(d,variables=c("region","adopt","soil"),mca_method="indicator",effect_B=9)
#' form_analysis(form_data(d),outcome="adopt",mca_variables=c("region","adopt","soil"),effect_B=0)
form_analysis <- function(data, variables = NULL, outcome = NULL, design = NULL,
                          mca_variables = NULL, mca_method = "adjusted",
                          effect_B = 199, seed = 123) {
  if(inherits(data,"agri_form_design")){design<-data;d<-data$data;x<-form_data(d,design=design)} else {x<-.aff_form(data);d<-x$data}
  vars<-intersect(variables %||% names(d),names(d));if(!length(vars)).aff_abort("No variables selected.")
  audit<-form_audit(x);plan<-form_plan(x,variables=vars,outcome=outcome,design=design);summary<-form_summary(x,vars)
  amap<-if(length(vars)>=2)tryCatch(assoc_matrix(x,vars,design=design),error=function(e)structure(list(error=conditionMessage(e)),class="agri_analysis_error")) else NULL
  focal<-list()
  if(!is.null(outcome)&&outcome%in%vars&&.aff_var_type(d[[outcome]])%in%c("nominal","binary","ordinal")){
    others<-setdiff(vars,outcome)
    for(v in others) if(.aff_var_type(d[[v]])%in%c("nominal","binary","ordinal")){
      key<-paste(v,outcome,sep="__")
      focal[[key]]<-tryCatch({tb<-assoc_table(if(is.null(design))x else design,v,outcome);list(table=tb,test=assoc_test(tb,design=design),effect=assoc_effect(tb,B=effect_B,seed=seed),residuals=assoc_residuals(tb))},error=function(e)structure(list(error=conditionMessage(e)),class="agri_analysis_error"))
    }
  }
  types<-vapply(d[vars],.aff_var_type,character(1));cats<-names(types)[types%in%c("nominal","binary","ordinal")];nums<-names(types)[types=="quantitative"]
  dimension<-NULL
  selected_mca<-intersect(mca_variables %||% cats,vars)
  if(length(selected_mca)>=3){dimension<-tryCatch(mca_fit(x,active=selected_mca,method=mca_method,nd=5),error=function(e)structure(list(error=conditionMessage(e),requested=mca_method,suggestion="Review sparse/degenerate categories or explicitly try method='indicator', 'Burt', 'JCA', or 'specific' when scientifically appropriate."),class="agri_analysis_error"))}
  else if(length(cats)>=1&&length(nums)>=1){dimension<-tryCatch(mixed_fit(x,variables=vars,nd=5),error=function(e)structure(list(error=conditionMessage(e)),class="agri_analysis_error"))}
  out<-list(call=match.call(),data=x,variables=vars,outcome=outcome,design=design,audit=audit,plan=plan,summary=summary,
            association_matrix=amap,focal_associations=focal,dimension=dimension,settings=list(mca_method=mca_method,effect_B=effect_B,seed=seed))
  class(out)<-"agri_form_analysis";out
}

#' Interpret an agriFormFlow result using deterministic rules
#'
#' @param x A supported agriFormFlow result object.
#' @param ... Additional arguments for class-specific methods.
#' @return Character vector containing a reproducible interpretation.
#' @export
#' @examples
#' d<-data.frame(a=factor(c("x","x","y","y","x","y")),b=factor(c("m","m","n","n","m","n")))
#' interpret(assoc_test(d,"a","b"))
#' interpret(assoc_effect(assoc_table(d,"a","b"),B=19))
#' interpret(form_plan(d,outcome="b"))
interpret <- function(x, ...) UseMethod("interpret")

#' @export
interpret.agri_form_plan <- function(x,...) {
  c(sprintf("The analysis goal is '%s'.",x$goal),apply(x$recommendations,1,function(r)sprintf("%s: %s. Rationale: %s",r[["stage"]],r[["method"]],r[["reason"]])),if(length(x$warnings))paste0("Caution: ",x$warnings)else character())
}
#' @export
interpret.agri_assoc_test <- function(x,...) {
  p<-x$p_value;sig<-if(is.finite(p)&&p<.05)"The data provide evidence against the null association model at the 0.05 level." else "The data do not provide strong evidence against the null association model at the 0.05 level."
  c(sprintf("Method: %s.%s",x$method,if(length(x$reason))paste0(" ",x$reason)else ""),if(is.finite(p))sprintf("p = %s. %s",format.pval(p,digits=3),sig)else "No scalar p-value was available.","Statistical association alone should not be interpreted as causation.")
}
#' @export
interpret.agri_assoc_effect <- function(x,...) {
  txt<-sprintf("Bias-corrected Cramer's V is %.3f",x$cramers_v);if(all(is.finite(x$cramers_v_confint)))txt<-paste0(txt,sprintf(" with a %.0f%% bootstrap interval from %.3f to %.3f",100*x$conf_level,x$cramers_v_confint[1],x$cramers_v_confint[2]))
  out<-c(paste0(txt,"."),if(is.finite(x$odds_ratio))sprintf("For this 2 x 2 table, the odds ratio is %.3f; its meaning depends on the row/column reference coding.",x$odds_ratio)else character())
  if(!is.null(x$ordinal_measures)&&nrow(x$ordinal_measures)) out<-c(out,sprintf("Ordinal structure was retained: Goodman-Kruskal gamma = %.3f and Kendall tau-b = %.3f.",x$ordinal_measures["Goodman Kruskal Gamma","estimate"],x$ordinal_measures["Kendall Tau-b","estimate"]))
  if(!is.null(x$directional_measures)&&nrow(x$directional_measures)) out<-c(out,"Directional nominal measures are available; interpret their direction relative to the row/column prediction target.")
  out
}
#' @export
interpret.agri_assoc_table <- function(x,top=4,...) {
  r<-assoc_residuals(x);r<-r[order(abs(r$residual),decreasing=TRUE),,drop=FALSE];r<-utils::head(r,top);c(sprintf("The table contains %.0f observations. Minimum expected count is %.2f and %.1f%% of cells are below 5.",x$n,x$sparse$min_expected,100*x$sparse$prop_below_5),apply(r,1,function(z)sprintf("Cell %s x %s is %s (observed %s, expected %.2f, adjusted residual %.2f).",z[["row"]],z[["column"]],z[["direction"]],z[["observed"]],as.numeric(z[["expected"]]),as.numeric(z[["residual"]]))))
}
#' @export
interpret.agri_ca <- function(x,axes=1:min(2,ncol(x$row$principal)),top=3,...) {
  out<-c(sprintf("Correspondence analysis used the %s backend. Total inertia is %.4f.",x$backend,x$inertia_total))
  if(is.finite(x$inertia_identity))out<-c(out,sprintf("For ordinary CA, total inertia equals chi-square/n within numerical tolerance: %.4f versus %.4f.",x$inertia_total,x$chisq/x$n))
  for(a in axes){rr<-sort(x$row$contrib[,a],decreasing=TRUE);cc<-sort(x$col$contrib[,a],decreasing=TRUE);out<-c(out,sprintf("Dimension %d accounts for %.1f%% of total inertia. Main row contributors: %s. Main column contributors: %s.",a,x$percent[a],paste(names(utils::head(rr,top)),collapse=", "),paste(names(utils::head(cc,top)),collapse=", ")))}
  c(out,"Interpret distances according to the selected CA scaling and use contribution and cos-squared quality before assigning substantive meaning to apparent proximity.")
}
#' @export
interpret.agri_mca <- function(x,axes=1:min(2,ncol(x$categories$coord)),top=5,...) {
  out<-c(sprintf("The MCA method is %s using %s.",x$method,x$engine))
  for(a in axes){ctr<-sort(x$categories$contrib[,a],decreasing=TRUE);labs<-names(utils::head(ctr,top));bad<-rownames(x$categories$cos2)[x$categories$cos2[,a]<.10];out<-c(out,sprintf("Dimension %d accounts for %.1f%% of the method-specific total inertia. Largest category contributors: %s.",a,x$percent[a],paste(labs,collapse=", ")));if(length(bad))out<-c(out,sprintf("Categories with cos-squared below 0.10 on dimension %d should not be strongly interpreted on that axis: %s.",a,paste(utils::head(bad,8),collapse=", ")))}
  if(length(x$passive))out<-c(out,paste0("Passive/excluded categories did not define the active solution: ",paste(x$passive,collapse=", "),"."));out
}
#' @export
interpret.agri_typology <- function(x,...) c(sprintf("The exploratory typology contains %d clusters obtained with %s clustering on dimensions %s.",x$k,x$method,paste(x$dims,collapse=", ")),"Cluster labels are descriptive exploratory typologies, not demonstrated natural populations or causal classes.")
#' @export
interpret.agri_mixed <- function(x,...) c(sprintf("Mixed-data factor analysis used %s with %d quantitative and %d categorical variables.",x$engine,length(x$quantitative),length(x$categorical)),"Interpret dimensions from variable/category contributions and representation quality, not from axis position alone.")
#' @export
interpret.agri_form_analysis <- function(x,...) {
  c("Integrated agriFormFlow analysis.",interpret(x$plan),if(!inherits(x$association_matrix,"agri_analysis_error")&&!is.null(x$association_matrix))"A pairwise effect-size association map was computed for the selected variables." else character(),if(inherits(x$dimension,"agri_analysis_error"))paste0("Dimensional analysis was not completed: ",x$dimension$error)else if(!is.null(x$dimension))interpret(x$dimension)else character())
}
#' @export
interpret.agri_assoc_stratified <- function(x,...) {
  g<-if(!is.null(x$overall)&&"general"%in%rownames(x$overall))x$overall["general",] else NULL
  out<-if(!is.null(g))sprintf("After controlling for %s, the general CMH statistic is %.3f (df %.0f, p = %s).",paste(x$strata,collapse=", "),as.numeric(g$Chisq),as.numeric(g$Df),format.pval(as.numeric(g$Prob),digits=3)) else sprintf("Stratified association was evaluated across %d strata.",dim(x$table)[3])
  if(!is.null(x$mantel_haenszel)) out<-c(out,sprintf("For the 2 x 2 x K structure, the common Mantel-Haenszel odds ratio is %.3f.",unname(x$mantel_haenszel$estimate)))
  if(!is.null(x$breslow_day)) out<-c(out,if(x$breslow_day$p.value<.05)"The Breslow-Day test indicates heterogeneous odds ratios, so a single common odds ratio should be interpreted cautiously." else "The Breslow-Day test did not provide strong evidence of heterogeneous stratum-specific odds ratios.")
  out
}
#' @export
interpret.agri_assoc_paired <- function(x,...) c(sprintf("Paired categorical responses were analyzed with %s.",x$result$method),sprintf("p = %s.",format.pval(x$p_value,digits=3)),"Because observations are paired/repeated, independent-sample contingency tests would not preserve the response dependence.")
#' @export
interpret.agri_assoc_ordinal <- function(x,...) {g<-x$measures[x$measures$measure=="Goodman-Kruskal gamma",];k<-x$measures[x$measures$measure=="Kendall tau-b",];out<-c(sprintf("Goodman-Kruskal gamma = %.3f (%.3f to %.3f).",g$estimate,g$conf_low,g$conf_high),sprintf("Kendall tau-b = %.3f (%.3f to %.3f).",k$estimate,k$conf_low,k$conf_high));if(!is.null(x$trend_test))out<-c(out,sprintf("The linear-by-linear ordered association test has p = %s.",format.pval(coin::pvalue(x$trend_test),digits=3)));out}
#' @export
interpret.agri_multiselect_assoc <- function(x,...) c(sprintf("Multiple-response inference retained within-respondent dependence using the MRCV backend (%s).",x$mode),if(is.finite(x$p_value))sprintf("The second-order Rao-Scott adjusted test has chi-square %.3f, df %.2f, p = %s.",x$statistic,x$df,format.pval(x$p_value,digits=3))else "Consult the stored bootstrap/backend test components for the requested inference type.")
#' @export
interpret.agri_weight_diagnostics <- function(x,...) {s<-x$summary;c(sprintf("The raw sample size is %d and Kish effective sample size is %.1f (%.1f%% of the raw n).",s$raw_n,s$kish_ess,100*s$ess_ratio),sprintf("The weight CV is %.3f and the weight-only Kish design effect is %.3f.",s$cv_weights,s$kish_design_effect),if(!is.null(x$trimming_sensitivity))"Trimming values are sensitivity diagnostics only; no weights were modified."else character())}
#' @export
interpret.agri_mca_dimdesc <- function(x,...) {if(identical(x$engine,"coordinate-based description")){z<-x$variables;z<-z[order(z$dimension,-z$eta2),];top<-do.call(rbind,lapply(split(z,z$dimension),utils::head,3));c(sprintf("MCA dimensions were described from the stored individual geometry (%s).",paste(x$axes,collapse=", ")),apply(top,1,function(r)sprintf("Dimension %s: %s has eta-squared %.3f.",r[["dimension"]],r[["variable"]],as.numeric(r[["eta2"]]))))}else c("MCA dimensions were characterized with GDAtools::dimdescr.","Consult the stored description for variable and category significance on each requested axis.")}
#' @export
interpret.agri_mca_ordered <- function(x,...) c(sprintf("Ordered MCA used %s on %d ordered variables.",x$engine,length(x$active)),sprintf("The first retained adjusted dimension accounts for %.1f%% of adjusted inertia.",x$inertia$percent[1]),"Category order was preserved in numeric coding; no nominal-MCA fallback was used.")
#' @export
interpret.agri_mca_between <- function(x,...) c(sprintf("Between-class MCA used %s to compare barycentres of '%s'.",x$engine,x$group),sprintf("Between-class structure represents %.2f%% of the total MCA inertia.",100*x$between_ratio),"Interpret group separation descriptively unless supported by a separately specified inferential design.")
#' @export
interpret.agri_sparse_categories <- function(x,...) c(sprintf("%d category rows were flagged using n < %s or proportion < %.3f.",nrow(x$flagged),x$min_n,x$min_prop),if(x$action=="collapse")sprintf("%d explicit recoding mappings were applied and recorded in provenance.",nrow(x$mapping))else "No category was collapsed automatically.")
#' @export
interpret.agri_schema_diff <- function(x,...) c(sprintf("Schema comparison found %d added and %d removed variables.",length(x$added_variables),length(x$removed_variables)),sprintf("There are %d type changes, %d level changes, and %d dictionary metadata changes.",nrow(x$type_changes),nrow(x$level_changes),nrow(x$metadata_changes)))

#' @export
interpret.default <- function(x,...) .aff_abort(sprintf("No deterministic interpretation method is available for class '%s'.",class(x)[1]))

#' Produce publication-oriented text from a result
#'
#' @param x A supported agriFormFlow object.
#' @param style `article` or `plain`.
#' @param collapse Collapse sentences into one paragraph.
#' @return Character text derived only from stored results.
#' @export
#' @examples
#' d<-data.frame(a=factor(c("x","x","y","y","x","y")),b=factor(c("m","m","n","n","m","n")))
#' report_text(assoc_test(d,"a","b"))
#' report_text(assoc_effect(assoc_table(d,"a","b"),B=19),style="article")
#' report_text(form_plan(d,outcome="b"),collapse=FALSE)
report_text <- function(x,style=c("article","plain"),collapse=TRUE) {
  style<-match.arg(style);z<-interpret(x);if(style=="article")z<-gsub("The data provide evidence against the null association model at the 0.05 level\\.","The association test was statistically significant at alpha = 0.05.",z);if(collapse)paste(z,collapse=" ")else z
}

#' Print integrated form analysis
#' @param x An `agri_form_analysis` object.
#' @param ... Ignored.
#' @export
print.agri_form_analysis <- function(x,...){cat("agriFormFlow integrated analysis\nVariables:",paste(x$variables,collapse=", "),"\n");print(x$plan);if(length(x$focal_associations))cat("Focal association analyses:",length(x$focal_associations),"\n");if(inherits(x$dimension,"agri_analysis_error"))cat("Dimensional analysis warning:",x$dimension$error,"\n")else if(!is.null(x$dimension))print(x$dimension);invisible(x)}
