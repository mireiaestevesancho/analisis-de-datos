# semilla fija antes de cada rpart y de cada randomForest
library(rpart)  # árboles CART
library(rpart.plot)  # dibujar árboles
library(rattle)  # fancyRpartPlot
library(randomForest)  # bosques aleatorios

## A0. Los datos
dat <- read.table("cuerpo.txt", header = TRUE)
dat$sexo <- factor(dat$sexo, labels = c("Mujer","Hombre"))

## A1. Árbol con dos variables
set.seed(1)
t1 <- rpart(sexo ~ C_cintura + C_pecho, data = dat,
            cp = 0.01)
fancyRpartPlot(t1, caption = NULL)
t1  # las reglas, en texto


## A4. Crecer mucho y después podar
set.seed(1)
t3 <- rpart(sexo ~ ., data = dat, cp = 0.0001)
printcp(t3)
plotcp(t3)

cp      <- t3$cptable
k       <- which.min(cp[, "xerror"])  # fila del mínimo
corte   <- cp[k, "xerror"] + cp[k, "xstd"]  # regla 1-ES
elegido <- cp[min(which(cp[, "xerror"] <= corte)), "CP"]
t4      <- prune(t3, cp = elegido)
fancyRpartPlot(t4, caption = NULL)

## A5. Predicción con el árbol
pred  <- predict(t4, type = "class")
tabla <- table(Real = dat$sexo, Predicho = pred)
addmargins(tabla)
round(100 * sum(diag(tabla)) / sum(tabla), 2)  # aciertos
round(100 * prop.table(tabla, 1), 1)  # % por fila

## A6. Train y test
set.seed(12456)
sel   <- sample(1:nrow(dat), size = 400)
train <- dat[sel, ]
test  <- dat[-sel, ]

set.seed(1)
a0 <- rpart(sexo ~ ., data = train, cp = 0.001)
printcp(a0)
pt <- predict(a0, newdata = test, type = "class")
tt <- table(Real = test$sexo, Predicho = pt)
addmargins(tt)
round(100 * (1 - sum(diag(tt))/sum(tt)), 1)  

