###########################################################
## Comparación de modelos para predecir el precio de casas
## 1) Regresión lineal
## 2) Árbol de regresión (rpart)
## 3) Random forest de regresión
###########################################################

## 0. Paquetes necesarios
library(rpart)
library(rpart.plot)   # opcional, solo para dibujar el árbol
library(randomForest) # para random forest

## 1. Cargar datos
## Suponiendo que houses.txt está en el directorio de trabajo
## y que ya los has leído como 'dat'. Si no:
dat <- read.table("houses.txt", header = TRUE)

str(dat)
head(dat)

## 2. Preparar variables -----------------------------

## Convertir variables categóricas en factores
dat$cent <- factor(dat$cent, labels = c("No", "Si"))
dat$punt <- factor(dat$punt,
                   labels = c("Mal", "Regular", "Bien", "Excelente"))

## Crear variable respuesta en log
dat$log_precio <- log(dat$precio)

## 3. Partición entrenamiento / test ------------------

set.seed(100)  # para reproducibilidad
n <- nrow(dat)
id_train <- sample(1:n, size = round(0.8 * n))  # 80% train

train <- dat[id_train, ]
test  <- dat[-id_train, ]

## 4. Definir fórmula común ---------------------------

form <- "log_precio ~ dorm + aseos + m2 + cent + punt"

## 5. Modelo 1: Regresión lineal ----------------------

mod_lm <- lm(form, data = train)

summary(mod_lm)

## Predicciones (escala log)
pred_lm_log <- predict(mod_lm, newdata = test)

## 6. Modelo 2: Árbol de regresión (rpart) ------------

mod_tree <- rpart(form,
                  data = train)  # para regresión

## Ver árbol y tabla de complejidad
printcp(mod_tree)
rpart.plot(mod_tree)

## selección del arbol
tcp = mod_tree$cptable
jmin = which.min(tcp[,4])
umbral = tcp[jmin,4] + tcp[jmin,5]
jsel = which.max((tcp[,4]-tcp[,5])<umbral)
cp_sel = tcp[jsel,1]

mod_tree = prune(mod_tree,cp = cp_sel)

## Predicciones (escala log)
pred_tree_log <- predict(mod_tree, newdata = test)

## 7. Modelo 3: Random forest de regresión ------------

#set.seed(1234)
mod_rf <- randomForest(log_precio ~.,data = train[,-1],
                       ntree = 500,   # nº de árboles
                       mtry  = 3,     # nº de predictores probados en cada split (ajustable)
                       importance = TRUE)

mod_rf

## Importancia de variables (opcional)
importance(mod_rf)
varImpPlot(mod_rf)

## Predicciones (escala log)
pred_rf_log <- predict(mod_rf, newdata = test)

## 8. Métricas de comparación -------------------------

## Funciones de ayuda
rmse <- function(y, yhat) sqrt(mean((y - yhat)^2))
mae  <- function(y, yhat) mean(abs(y - yhat))
r2   <- function(y, yhat) 1 - sum((y - yhat)^2) / sum((y - mean(y))^2)

## 8a) Comparación en escala log(precio)
y_test_log <- test$log_precio

res_log <- data.frame(
  Modelo = c("Regresión lineal", "Árbol rpart", "Random forest"),
  RMSE_log = c(
    rmse(y_test_log, pred_lm_log),
    rmse(y_test_log, pred_tree_log),
    rmse(y_test_log, pred_rf_log)
  ),
  MAE_log = c(
    mae(y_test_log, pred_lm_log),
    mae(y_test_log, pred_tree_log),
    mae(y_test_log, pred_rf_log)
  ),
  R2_log = c(
    r2(y_test_log, pred_lm_log),
    r2(y_test_log, pred_tree_log),
    r2(y_test_log, pred_rf_log)
  )
)

res_log

## 8b) Comparación en escala original (precio en dólares)
## Ojo: aquí exponenciamos las predicciones

y_test <- test$precio

pred_lm    <- exp(pred_lm_log)
pred_tree  <- exp(pred_tree_log)
pred_rf    <- exp(pred_rf_log)

res_orig <- data.frame(
  Modelo = c("Regresión lineal", "Árbol rpart", "Random forest"),
  RMSE = c(
    rmse(y_test, pred_lm),
    rmse(y_test, pred_tree),
    rmse(y_test, pred_rf)
  ),
  MAE = c(
    mae(y_test, pred_lm),
    mae(y_test, pred_tree),
    mae(y_test, pred_rf)
  ),
  R2 = c(
    r2(y_test, pred_lm),
    r2(y_test, pred_tree),
    r2(y_test, pred_rf)
  )
)

res_orig

## 9. Comentario para el Rmarkdown (texto que podrías usar)
##
## - Todos los modelos se ajustaron sobre log(precio) para hacer
##   la comparación en la misma escala.
## - Random forest suele capturar mejor relaciones no lineales
##   y posibles interacciones, por lo que a menudo obtiene el
##   RMSE más bajo.
## - El árbol rpart es más interpretable, aunque generalmente
##   menos preciso que el random forest.
## - La regresión lineal permite una interpretación paramétrica
##   de los efectos de cada predictor sobre log(precio).
