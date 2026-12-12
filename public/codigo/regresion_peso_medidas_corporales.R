library(MASS)

## Datos
dat = read.table("cuerpo.txt", header = TRUE)
dat$sexo = factor(dat$sexo, labels = c("Mujer", "Hombre"))

## 1. Modelo lineal y diagnosis
m1 = lm(peso ~ ., data = dat)
m2 = step(m1, trace = 0)
summary(m2)
plot(predict(m2), residuals(m2), col = dat$sexo, pch = 19, cex = 1.3)

## 2. Interacciones con el sexo
m3 = lm(peso ~ . * sexo, data = dat)
anova(m1, m3)
m4 = step(m3, trace = 0)
summary(m4)
plot(predict(m4), residuals(m4), col = dat$sexo, pch = 19, cex = 1.3)


## 3. Modelo log-log
datl = dat
num = sapply(dat, is.numeric)
datl[num] = log(dat[num])
m5 = step(lm(peso ~ . * sexo, data = datl), trace = 0)
summary(m5)
plot(predict(m5), residuals(m5), col = dat$sexo, pch = 19)
qqnorm(residuals(m5))

## 4. Box-Cox y raíz cúbica
bc = boxcox(m4, lambda = seq(-1, 1.5, 0.05))
bc$x[which.max(bc$y)]
m6 = step(lm(peso^(1/3) ~ . * sexo, data = dat), trace = 0)
summary(m6)
pred = predict(m6); res = residuals(m6)
plot(pred, res, col = dat$sexo, pch = 19, cex = 1.3)
abline(h = 0, lty = 2)
for (k in 1:2) {
  i = dat$sexo == levels(dat$sexo)[k]
  lines(lowess(pred[i], res[i]), col = k, lwd = 3)
}

## 5. Comparación de modelos (error en kg)
m7 = step(lm(log(peso) ~ . * sexo, data = dat), trace = 0)
rmse = function(y, yhat) sqrt(mean((y - yhat)^2))
loo_kg = function(m, inv) {
  h = hatvalues(m); e = residuals(m)
  yt_loo = fitted(m) + e - e/(1 - h)
  sqrt(mean((dat$peso - inv(yt_loo))^2))
}
c(lineal = rmse(dat$peso, predict(m4)),
  raiz3 = rmse(dat$peso, predict(m6)^3),
  logy = rmse(dat$peso, exp(predict(m7))),
  loglog = rmse(dat$peso, exp(predict(m5))))
c(lineal = loo_kg(m4, identity),
  raiz3 = loo_kg(m6, function(z) z^3),
  logy = loo_kg(m7, exp),
  loglog = loo_kg(m5, exp))

## 6. Simplificación
m6b = update(m6, . ~ . - C_pecho:sexo - C_tobillo:sexo - C_tobillo)
anova(m6b, m6)
loo_kg(m6b, function(z) z^3)

## 7. Observación atípica
r = rstudent(m6b)
i = which.min(r)
r[i]
min(1, nrow(dat) * 2 * pt(-abs(r[i]), df.residual(m6b) - 1))
dat[i, ]
m6c = update(m6b, subset = -i)
round(cbind(con = coef(m6b), sin = coef(m6c)), 5)

## 8. Modelo final: coeficientes y efectos en kg
summary(m6b)
confint(m6b)
pm = tapply(dat$peso, dat$sexo, mean)
b = coef(m6b)
bH = b
for (v in c("A_tobillo", "C_hombros", "C_gemelo"))
  bH[v] = b[v] + b[paste0(v, ":sexoHombre")]
vars = names(b)[2:16]
round(cbind(Mujer = 3 * pm["Mujer"]^(2/3) * b[vars],
            Hombre = 3 * pm["Hombre"]^(2/3) * bH[vars]), 3)
