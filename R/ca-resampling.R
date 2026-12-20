# Internal CA resampling contracts. No dependency on optional engines here.
.aff_ca_resample_int <- function(x,name,minimum=1L) {
  if(!is.numeric(x)||length(x)!=1L||!is.finite(x)||x<minimum||x!=floor(x)||x>.Machine$integer.max)
    .aff_abort(sprintf("`%s` must be an integer >= %d within the integer range.",name,minimum))
  as.integer(x)
}
.aff_ca_probability <- function(x,name,open=TRUE) {
  if(!is.numeric(x)||length(x)!=1L||!is.finite(x)||x<0||x>1||(open&&(x==0||x==1)))
    .aff_abort(sprintf("Invalid probability for `%s`.",name))
}
.aff_ca_seed <- function(seed) {
  if(!is.null(seed)) .aff_ca_resample_int(seed,"seed",0L)
  invisible(NULL)
}
.aff_ca_with_seed <- function(seed,fun) {
  if(is.null(seed)) return(fun())
  had <- exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)
  old <- if(had) get(".Random.seed",envir=.GlobalEnv,inherits=FALSE) else NULL
  kind <- RNGkind()
  on.exit({do.call(RNGkind,as.list(kind));if(had) assign(".Random.seed",old,envir=.GlobalEnv) else if(exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv)},add=TRUE)
  set.seed(seed);fun()
}
.aff_ca_capture_draw <- function(fun) {
  w <- character(); err <- NA_character_
  val <- tryCatch(withCallingHandlers(fun(),warning=function(e) {
    w <<- c(w,conditionMessage(e)); invokeRestart("muffleWarning")
  }),error=function(e){err <<- conditionMessage(e);NULL})
  list(value=val,error=err,warning=if(length(w)) paste(unique(w),collapse=" | ") else NA_character_)
}
.aff_ca_sample_table <- function(tab,scheme) {
  out <- matrix(0,nrow(tab),ncol(tab),dimnames=dimnames(tab))
  if(scheme=="multinomial") {out[] <- stats::rmultinom(1L,sum(tab),as.vector(tab))[,1L]
  } else if(scheme=="poisson") {out[] <- stats::rpois(length(tab),as.vector(tab))
  } else if(scheme=="rowsfixed") {for(i in seq_len(nrow(tab))) out[i,] <- stats::rmultinom(1L,sum(tab[i,]),tab[i,])[,1L]
  } else if(scheme=="columnsfixed") {for(j in seq_len(ncol(tab))) out[,j] <- stats::rmultinom(1L,sum(tab[,j]),tab[,j])[,1L]
  } else .aff_abort("Unknown sampling scheme.")
  out
}
# Use the same orthogonal transform on both clouds, weighted by reference masses.
.aff_ca_align_clouds <- function(ref,r,c,alignment) {
  A <- rbind(sweep(ref$row$principal,1,sqrt(ref$row$mass),"*"),sweep(ref$col$principal,1,sqrt(ref$col$mass),"*"))
  D <- rbind(sweep(r,1,sqrt(ref$row$mass),"*"),sweep(c,1,sqrt(ref$col$mass),"*"))
  k <- ncol(A); M <- crossprod(D,A)
  if(alignment=="sign") {Q <- diag(ifelse(diag(M)<0,-1,1),nrow=k,ncol=k)
  } else {z <- svd(M);Q <- z$u%*%t(z$v)}
  list(row=r%*%Q,col=c%*%Q,rotation=Q)
}
.aff_ca_boot_draw <- function(tab,ref,type,alignment,resampling) {
  tb <- .aff_ca_sample_table(tab,resampling); k <- ref$nd_retained
  if(any(rowSums(tb)==0)||any(colSums(tb)==0)) .aff_abort("Zero bootstrap margin; reference categories not all estimable.")
  if(type=="partial") {
    rp <- sweep(tb,1,rowSums(tb),"/"); cp <- sweep(t(tb),1,colSums(tb),"/")
    r <- sweep(rp,2,ref$col$mass,"-")%*%ref$col$standard
    c <- sweep(cp,2,ref$row$mass,"-")%*%ref$row$standard
    return(list(row=r,col=c,rotation=diag(k)))
  }
  f <- ca_fit(tb,nd=k,backend=ref$backend)
  if(f$nd_retained!=k) .aff_abort("Bootstrap rank below retained reference dimension.")
  if(!identical(dimnames(f$row$principal),dimnames(ref$row$principal))||!identical(dimnames(f$col$principal),dimnames(ref$col$principal)))
    .aff_abort("Bootstrap coordinate labels differ from reference.")
  out <- .aff_ca_align_clouds(ref,f$row$principal,f$col$principal,alignment)
  out$eigen <- f$eigen;out$total <- f$inertia_total;out
}
.aff_ca_boot_summary <- function(a,ok,level,adequate) {
  alpha <- (1-level)/2
  do.call(rbind,lapply(seq_len(dim(a)[1]),function(i) do.call(rbind,lapply(seq_len(dim(a)[2]),function(j) {
    v <- a[i,j,ok]; q <- if(adequate) stats::quantile(v,c(alpha,1-alpha),names=FALSE) else c(NA_real_,NA_real_)
    data.frame(point=dimnames(a)[[1]][i],dimension=j,mean=if(adequate) mean(v) else NA_real_,
      se=if(adequate) stats::sd(v) else NA_real_,lower=q[1],upper=q[2],n=length(v))
  }))))
}
