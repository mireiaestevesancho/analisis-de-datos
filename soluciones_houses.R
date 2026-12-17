# =====================================================================
#  SOLUCIONES - Practicas de arboles de regresion I y II  (houses.txt)
#  Analisis de Datos - 4o GITI - ETSII-UPM - Curso 2026/27
#  Ejecutar en la carpeta donde este houses.txt
# =====================================================================

library(rpart)
library(rpart.plot)

h = read.table("houses.txt", header = TRUE)
h$cent = factor(h$cent, labels = c("No centrico", "Centrico"))
h$punt = factor(h$punt, labels = c("mal", "regular", "bien", "excelente"))
set.seed(2026)
sel   = sample(1:nrow(h), size = round(0.8 * nrow(h)))
train = h[sel, ];  test = h[-sel, ]
y = train$precio;  n = nrow(train);  VT = sum((y - mean(y))^2)

# ============================ PRACTICA I =============================

## 1-2  Descriptiva -----------------------------------------------------
c(n = n, media = mean(y), sd = sd(y)); range(train$m2)
tapply(y, train$punt, mean);  table(train$punt)
tapply(y, train$cent, mean);  VT

## 3-5  El criterio de particion, a mano --------------------------------
RSS.cortes = function(x, y) {
  s = sort(unique(x)); s = s[-length(s)]
  data.frame(corte = s, RSS = sapply(s, function(u) {
    iz = x <= u
    sum((y[iz] - mean(y[iz]))^2) + sum((y[!iz] - mean(y[!iz]))^2) }))
}
r.m2 = RSS.cortes(train$m2, y)
r.do = RSS.cortes(train$dorm, y)
r.as = RSS.cortes(train$aseos, y)
plot(r.m2$corte, r.m2$RSS/1e14, type = "l", lwd = 2, col = "blue",
     ylim = c(1.25, 2.45), xlim = c(0, 580),
     xlab = "corte s (dorm y aseos multiplicados por 40)",
     ylab = "RSS(s) dividido por 1e14")
lines(r.do$corte*40, r.do$RSS/1e14, lwd = 2, col = "red")
lines(r.as$corte*40, r.as$RSS/1e14, lwd = 2, col = "darkgreen")
legend("top", c("m2","dorm","aseos"), lwd = 2, horiz = TRUE, bty = "n",
       col = c("blue","red","darkgreen"))
for (v in c("m2","dorm","aseos")) {
  r = RSS.cortes(train[[v]], y); b = r[which.min(r$RSS), ]
  cat(sprintf("%-6s corte %6.1f  RSS %11.5e  R2 ganado %.4f\n",
              v, b$corte, b$RSS, 1 - b$RSS/VT)) }

RSS.de = function(iz, y)
  sum((y[iz]-mean(y[iz]))^2) + sum((y[!iz]-mean(y[!iz]))^2)
for (v in c("cent","punt")) {                 # todas las particiones binarias
  x = train[[v]]; niv = levels(x); L = length(niv)
  sub = list(niv[1])
  if (L > 2) for (k in 1:(L-2))
    sub = c(sub, lapply(combn(niv[-1], k, simplify = FALSE),
                        function(s) c(niv[1], s)))
  rr = sapply(sub, function(s) RSS.de(x %in% s, y))
  cat(sprintf("%-6s %d particiones  mejor RSS %11.5e  R2 %.4f  grupo: %s\n",
      v, length(sub), min(rr), 1-min(rr)/VT,
      paste(sub[[which.min(rr)]], collapse = "+"))) }

## 6  Comprobacion con rpart --------------------------------------------
set.seed(123)
t1 = rpart(precio ~ dorm + aseos + m2 + cent + punt, data = train,
           method = "anova",
           control = rpart.control(cp = 0.001, minsplit = 20, xval = 10))
t1$splits[1, , drop = FALSE]        # improve = R2 ganado;  index = punto medio

## 7-9  Arbol podado, hojas, R2 -----------------------------------------
tab = t1$cptable
xe = tab[,"xerror"]; xs = tab[,"xstd"]
im = which.min(xe);  umbral = xe[im] + xs[im];  i1 = which(xe <= umbral)[1]
t2 = prune(t1, cp = tab[i1, "CP"])
rpart.plot(t2)

hoja = t2$where
cbind(n     = tapply(y, hoja, length),
      perc  = round(100*tapply(y, hoja, length)/n, 1),
      media = round(tapply(y, hoja, mean)),
      sd    = round(tapply(y, hoja, sd)))
RSS.arbol = sum(tapply(y, hoja, function(v) sum((v - mean(v))^2)))
c(RSS = RSS.arbol, rel.error = RSS.arbol/VT, R2 = 1 - RSS.arbol/VT)

## 10  Variables e importancia ------------------------------------------
unique(as.character(t2$frame$var[t2$frame$var != "<leaf>"]))
signif(t2$variable.importance, 4)

## 11-13  Tabla de complejidad ------------------------------------------
printcp(t1)
data.frame(CP = tab[,"CP"],
           caida = c(-diff(tab[,"rel error"])/diff(tab[,"nsplit"]), NA))

## 14-15  Seleccion y poda ----------------------------------------------
plotcp(t1)
cat("minimo fila", im, "nsplit", tab[im,"nsplit"],
    "| umbral", round(umbral,6),
    "| 1-SE fila", i1, "nsplit", tab[i1,"nsplit"],
    "cp", signif(tab[i1,"CP"],6), "\n")
c(hojas.t1 = sum(t1$frame$var=="<leaf>"), hojas.t2 = sum(t2$frame$var=="<leaf>"))
c(R2.t1 = 1 - tab[nrow(tab),"rel error"],
  R2.t2 = 1 - t2$cptable[nrow(t2$cptable),"rel error"])

## 16  Diez semillas ------------------------------------------------------
t(sapply(1:10, function(s) {
  set.seed(s)
  f = rpart(precio ~ dorm+aseos+m2+cent+punt, data = train,
            control = rpart.control(cp = 0.001, minsplit = 20, xval = 10))
  tt = f$cptable; m = which.min(tt[,"xerror"])
  i = which(tt[,"xerror"] <= tt[m,"xerror"] + tt[m,"xstd"])[1]
  c(minimo = tt[m,"nsplit"], se1 = tt[i,"nsplit"]) }))

# ============================ PRACTICA II ============================

poda.1se = function(f) {                      # misma regla, para reutilizar
  tt = f$cptable; m = which.min(tt[,"xerror"])
  prune(f, cp = tt[which(tt[,"xerror"] <= tt[m,"xerror"] + tt[m,"xstd"])[1], "CP"]) }
hojas = function(t) sum(t$frame$var == "<leaf>")
R2aj  = function(t) 1 - t$cptable[nrow(t$cptable), "rel error"]

## 1  log(m2) como regresor ---------------------------------------------
tr = train; tr$m2 = log(tr$m2)
set.seed(123)
a2 = poda.1se(rpart(precio ~ dorm+aseos+m2+cent+punt, data = tr, method = "anova",
                    control = rpart.control(cp = 0.001, minsplit = 20, xval = 10)))
c(hojas = hojas(a2), R2 = R2aj(a2))
all.equal(unname(predict(t2)), unname(predict(a2)))      # TRUE
c(corte.original = 257.5, corte.log = log(257.5))

## 2  log(precio) como respuesta ----------------------------------------
set.seed(123)
b2 = poda.1se(rpart(log(precio) ~ dorm+aseos+m2+cent+punt, data = train,
                    method = "anova",
                    control = rpart.control(cp = 0.001, minsplit = 20, xval = 10)))
hojas(b2);  rownames(b2$splits)[1]            # 15 hojas, la raiz es punt

## 3  punt numerica -------------------------------------------------------
tn = train; tn$punt = as.numeric(tn$punt)
set.seed(123)
c2 = poda.1se(rpart(precio ~ dorm+aseos+m2+cent+punt, data = tn, method = "anova",
                    control = rpart.control(cp = 0.001, minsplit = 20, xval = 10)))
c(hojas = hojas(c2), R2 = R2aj(c2))
all.equal(unname(predict(t2)), unname(predict(c2)))      # TRUE
round(tapply(y, train$punt, mean))            # crecientes con el codigo

## 4-5  Comparacion en test ----------------------------------------------
yt = test$precio;  VTt = sum((yt - mean(yt))^2)
R2t  = function(p) 1 - sum((yt - p)^2)/VTt
RMSE = function(p) sqrt(mean((yt - p)^2))
m1 = lm(precio ~ dorm + aseos + m2 + cent + punt, data = train)
m3 = lm(precio ~ m2*cent + dorm + aseos + punt,   data = train)
rbind(arbol      = c(R2 = R2t(predict(t2, newdata=test)), RMSE = RMSE(predict(t2, newdata=test))),
      lm         = c(R2t(predict(m1, newdata=test)),      RMSE(predict(m1, newdata=test))),
      lm.interac = c(R2t(predict(m3, newdata=test)),      RMSE(predict(m3, newdata=test))))
summary(m3)$coefficients["m2:centCentrico", ]

## 6  Limites del arbol ---------------------------------------------------
nv = data.frame(dorm = 4, aseos = 3, m2 = c(300, 500, 800, 2000),
                cent = factor("Centrico",  levels = levels(h$cent)),
                punt = factor("excelente", levels = levels(h$punt)))
data.frame(m2 = nv$m2,
           arbol = round(predict(t2, newdata = nv)),
           lm    = round(predict(m1, newdata = nv)))
max(predict(t2))                              # el techo del arbol
c(excelente.train = sum(train$punt=="excelente"),
  excelente.test  = sum(test$punt =="excelente"))
