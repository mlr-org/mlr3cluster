weka_control = function(pv) {
  names(pv) = chartr("_", "-", names(pv))
  invoke(RWeka::Weka_control, .args = pv)
}

#' @export
marshal_model.Weka_clusterer = function(model, inplace = FALSE, ...) {
  rJava::.jcache(model$clusterer)
  set_class(
    list(marshaled = model, packages = c("mlr3", "mlr3cluster", "RWeka")),
    c("Weka_clusterer_marshaled", "marshaled")
  )
}

#' @export
unmarshal_model.Weka_clusterer_marshaled = function(model, inplace = FALSE, ...) {
  model$marshaled
}

#' @export
marshal_model.XMeans = function(model, inplace = FALSE, ...) {
  model$clusterer = rJava::.jserialize(model$clusterer)
  set_class(
    list(marshaled = model, packages = c("mlr3", "mlr3cluster", "RWeka")),
    c("XMeans_marshaled", "marshaled")
  )
}

#' @export
unmarshal_model.XMeans_marshaled = function(model, inplace = FALSE, ...) {
  RWeka::WPM("load-packages")
  model = model$marshaled
  stream = rJava::.jnew("java/io/ByteArrayInputStream", rJava::.jarray(model$clusterer))
  clusterer = rJava::J("weka.core.SerializationHelper")$read(rJava::.jcast(stream, "java/io/InputStream"))
  model$clusterer = rJava::.jcast(clusterer, "java/lang/Object")
  model
}
