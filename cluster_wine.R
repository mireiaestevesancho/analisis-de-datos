# Solución ejercicio cluster wine (código extraído del Rmd de clase)

wine <- read.table("wine.txt", header = TRUE)
dim(wine)
table(wine$Type)

x <- wine[, -1]     # las 13 variables químicas
tipo <- wine$Type   # la variedad verdadera: no se toca hasta el apartado 7

tabla <- data.frame(media  = apply(x, 2, mean),
                    desv   = apply(x, 2, sd),
                    minimo = apply(x, 2, min),
                    maximo = apply(x, 2, max))
tabla <- tabla[order(-tabla$desv), ]
knitr::kable(round(tabla, 2), caption = "Las 13 variables, ordenadas por desviación típica")

max(tabla$desv) / min(tabla$desv)

dif2 <- (x[1, ] - x[2, ])^2       # las 13 diferencias al cuadrado
sqrt(sum(dif2))                   # la distancia euclídea
reparto <- 100 * as.numeric(dif2) / sum(dif2)
names(reparto) <- names(x)
round(sort(reparto, decreasing = TRUE), 2)

z <- scale(x)
round(apply(z, 2, mean), 10)
apply(z, 2, sd)

contribucion <- numeric(13)
for (j in 1:13) contribucion[j] <- mean(dist(z[, j])^2)
round(contribucion, 10)

z8 <- z[1:8, ]

sqrt(sum((z8[1, ] - z8[2, ])^2))   # a mano, con la fórmula
as.matrix(dist(z8))[1, 2]          # lo que da dist()

d8 <- dist(z8)
round(as.matrix(d8), 2)

min(d8)
max(d8)

h.simple   <- hclust(d8, method = "single")
h.completo <- hclust(d8, method = "complete")
round(h.simple$height, 2)
round(h.completo$height, 2)
par(mfrow = c(1, 2))
plot(h.simple,   hang = -1, main = "Enlace simple",   xlab = "", sub = "")
plot(h.completo, hang = -1, main = "Enlace completo", xlab = "", sub = "")

max(h.completo$height)
max(d8)

d <- dist(z)
par(mfrow = c(2, 2), mar = c(1, 4, 2, 1))
for (metodo in c("single", "complete", "average", "ward.D2")) {
  plot(hclust(d, method = metodo), hang = -1, labels = FALSE,
       main = metodo, xlab = "", sub = "")
}

for (metodo in c("single", "complete", "average", "ward.D2")) {
  g <- cutree(hclust(d, method = metodo), k = 3)
  cat(metodo, ":", table(g), "\n")
}

fit <- hclust(d, method = "ward.D2")

for (k in 2:6) cat("k =", k, ":", table(cutree(fit, k)), "\n")

altura <- tail(fit$height, 10)   # fusiones que dejan 10, 9, ..., 1 grupos
grupos <- 10:1
plot(grupos, altura, type = "b", pch = 19,
     xlab = "número de grupos tras la fusión", ylab = "altura de la fusión")
round(data.frame(grupos, altura = round(altura, 2)), 2)

g <- cutree(fit, k = 3)
g20 <- cutree(fit, h = 20)
table(g, g20)

all(diff(fit$height) >= 0)

centroides <- aggregate(x, by = list(grupo = g), FUN = mean)
knitr::kable(round(centroides[, 1:8], 2))
knitr::kable(round(centroides[, c(1, 9:14)], 2))

medias.z <- aggregate(as.data.frame(z), by = list(grupo = g), FUN = mean)
knitr::kable(round(medias.z[, 1:8], 2))
knitr::kable(round(medias.z[, c(1, 9:14)], 2))

recorrido <- apply(medias.z[, -1], 2, function(v) max(v) - min(v))
round(sort(recorrido, decreasing = TRUE), 2)

par(mfrow = c(2, 2), mar = c(3, 4, 2, 1))
for (v in c("Flavanoids", "Dilution", "Phenols", "Proline")) {
  boxplot(x[, v] ~ g, xlab = "", ylab = v, main = v, col = "grey90")
}

tabla.g <- table(grupo = g, variedad = tipo)
tabla.g

coinciden <- sum(diag(tabla.g))
coinciden
round(100 * coinciden / nrow(wine), 1)

descolocadas <- which(g != tipo)
descolocadas
tipo[descolocadas]

source("prinfact.R")
sol <- prinfact(x, 2)
round(sol$variances, 3)
plot(sol$scores[, 1], sol$scores[, 2], col = g, pch = 19, cex = 0.8,
     xlab = "Componente 1", ylab = "Componente 2")
points(sol$scores[descolocadas, 1], sol$scores[descolocadas, 2],
       pch = 1, cex = 2.2, lwd = 2)
legend("bottomleft", legend = paste("grupo", 1:3), col = 1:3, pch = 19, bty = "n")

centros <- as.matrix(aggregate(as.data.frame(z), by = list(g), FUN = mean)[, -1])
margen <- numeric(nrow(z))
for (i in 1:nrow(z)) {
  d.i <- sqrt(colSums((t(centros) - z[i, ])^2))   # distancias a los 3 centroides
  margen[i] <- min(d.i[-g[i]]) - d.i[g[i]]
}
round(median(margen), 2)            # mediana en las 178
round(median(margen[descolocadas]), 2)   # mediana en las 13 descolocadas
sum(margen[descolocadas] <= quantile(margen, 0.25))

fit.sin <- hclust(dist(x), method = "ward.D2")
g.sin <- cutree(fit.sin, k = 3)
table(grupo = g.sin, variedad = tipo)

round(aggregate(x[, c("Proline", "Magnesium")],
                by = list(grupo = g.sin), FUN = mean), 1)

set.seed(1)
km <- kmeans(z, centers = 3, nstart = 25)
table(jerarquico = g, kmeans = km$cluster)

table(kmeans = km$cluster, variedad = tipo)
