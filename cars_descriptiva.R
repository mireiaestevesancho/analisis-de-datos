# ============================================================
# Estadistica descriptiva del conjunto de datos cars.txt
# ============================================================
# El fichero recoge 391 automoviles con su consumo (mpg), cilindrada
# (engine, pulgadas cubicas), potencia (horse, CV), peso (weight,
# libras), aceleracion de 0 a 60 mph (accel, segundos), origen
# (origin: 1 = USA, 2 = Europa, 3 = Japon) y numero de cilindros
# (cylinders). Este script asume que "cars.txt" esta en la misma
# carpeta que este archivo; si no, cambia el directorio de trabajo
# con setwd() antes de leer los datos.

colores_origen <- c("tomato", "steelblue", "forestgreen")

# ------------------------------------------------------------
# 1. Carga y estructura de los datos
# ------------------------------------------------------------

dat <- read.table("cars.txt", header = TRUE)

dim(dat)     # filas (coches) y columnas (variables)
names(dat)   # nombres de las variables
str(dat)     # tipo de cada variable y primeros valores

# origin es una variable categorica codificada como 1/2/3; la
# convertimos en factor para que las tablas y graficos muestren las
# etiquetas en vez de los codigos.
dat$origin <- factor(dat$origin, levels = c(1, 2, 3), labels = c("USA", "Europa", "Japon"))

# ------------------------------------------------------------
# 2. Consumo en litros/100km en lugar de mpg (por linealidad)
# ------------------------------------------------------------
# mpg (millas por galon) es una medida de RENDIMIENTO: cuanto mayor,
# menos combustible se gasta. Es inversamente proporcional al
# consumo real. Como el peso, la potencia o la cilindrada del motor
# se relacionan de forma aproximadamente lineal con la cantidad de
# combustible que se quema (no con su inversa), trabajar con mpg
# introduce una curvatura artificial en esas relaciones. Por eso
# conviene pasar el consumo a litros cada 100 km, que sí guarda una
# relacion mas lineal con esas variables:
#
#   litros/100km = 235.214 / mpg
#
# A partir de aqui usaremos "consumo" (litros/100km) en vez de mpg
# para todo lo que tenga que ver con correlaciones o regresion.
dat$consumo <- 235.214 / dat$mpg

# Comprobacion numerica de la mejora de linealidad: la correlacion
# (en valor absoluto) con peso y con potencia es mayor usando
# consumo que usando mpg.
cat("Correlacion peso - mpg:    ", round(cor(dat$weight, dat$mpg), 3), "\n")
cat("Correlacion peso - consumo:", round(cor(dat$weight, dat$consumo), 3), "\n")
cat("Correlacion potencia - mpg:    ", round(cor(dat$horse, dat$mpg), 3), "\n")
cat("Correlacion potencia - consumo:", round(cor(dat$horse, dat$consumo), 3), "\n")

# Comprobacion grafica: a la izquierda, peso frente a mpg, con una
# curva claramente no lineal; a la derecha, peso frente a consumo,
# mucho mas cercano a una recta.
op <- par(mfrow = c(1, 2))
plot(dat$weight, dat$mpg, pch = 19, col = "grey40",
     xlab = "Peso (lb)", ylab = "Consumo (mpg)",
     main = paste0("Peso vs mpg  (r = ", round(cor(dat$weight, dat$mpg), 2), ")"))
lines(lowess(dat$weight, dat$mpg), col = "red", lwd = 2)

plot(dat$weight, dat$consumo, pch = 19, col = "grey40",
     xlab = "Peso (lb)", ylab = "Consumo (l/100km)",
     main = paste0("Peso vs consumo  (r = ", round(cor(dat$weight, dat$consumo), 2), ")"))
abline(lm(consumo ~ weight, data = dat), col = "red", lwd = 2)
par(op)

# ------------------------------------------------------------
# 3. Resumen descriptivo global
# ------------------------------------------------------------

vars_continuas <- c("consumo", "mpg", "engine", "horse", "weight", "accel")

summary(dat[, vars_continuas])

resumen <- data.frame(
  media    = sapply(dat[, vars_continuas], mean),
  desv_tip = sapply(dat[, vars_continuas], sd),
  minimo   = sapply(dat[, vars_continuas], min),
  mediana  = sapply(dat[, vars_continuas], median),
  maximo   = sapply(dat[, vars_continuas], max)
)
print(round(resumen, 2))

# ------------------------------------------------------------
# 4. Variables categoricas: origen y numero de cilindros
# ------------------------------------------------------------

table(dat$origin)
round(100 * prop.table(table(dat$origin)), 1)

table(dat$cylinders)
round(100 * prop.table(table(dat$cylinders)), 1)

op <- par(mfrow = c(1, 2))
barplot(table(dat$origin), col = colores_origen, border = "white",
        main = "Coches por origen", xlab = "Origen", ylab = "Frecuencia")
pie(table(dat$origin), col = colores_origen, main = "Distribucion por origen")
par(op)

# Barras de cilindros, con el porcentaje de cada uno encima.
tab_cil <- table(dat$cylinders)
prop_cil <- prop.table(tab_cil)
op <- par(mar = c(4, 4, 3, 1))
bp <- barplot(tab_cil, col = "steelblue", border = "white",
              xlab = "Numero de cilindros", ylab = "Frecuencia",
              main = "Numero de cilindros")
text(bp, tab_cil, labels = paste0(round(100 * prop_cil, 1), "%"), pos = 3, cex = 0.9)
par(op)

# ------------------------------------------------------------
# 5. Descriptiva de las variables continuas por origen
# ------------------------------------------------------------

# Media de cada variable continua dentro de cada origen.
medias_por_origen <- sapply(vars_continuas[-2], function(v) tapply(dat[[v]], dat$origin, mean))
medias_por_origen <- t(medias_por_origen)  # una fila por variable, columnas USA/Europa/Japon

# Como aqui hay tres grupos (no dos, como en un sexo), en vez de una
# unica diferencia usamos el rango entre las medias de los tres
# origenes: la distancia entre el origen con la media mas alta y el
# de la media mas baja. Ese rango se expresa en porcentaje sobre la
# media global de la variable, para que se puedan comparar variables
# con escalas tan distintas como el peso (miles de libras) y la
# aceleracion (unidades de segundos); en valor absoluto, el peso
# parecería siempre "la variable que mas distingue" solo por su
# escala, y no es asi.
rango_medias <- apply(medias_por_origen, 1, function(x) max(x) - min(x))
rango_pct <- 100 * rango_medias / sapply(dat[, vars_continuas[-2]], mean)

tabla_origen <- data.frame(round(medias_por_origen, 2),
                            rango = round(rango_medias, 2),
                            rango_pct = round(rango_pct, 1))
tabla_origen <- tabla_origen[order(-tabla_origen$rango_pct), ]
print(tabla_origen)

# Grafico de barras de ese rango porcentual, con el nombre de la
# variable como etiqueta, para ver de un vistazo que variables
# distinguen mas el origen de un coche.
op <- par(mar = c(6, 4, 3, 1))
barplot(tabla_origen$rango_pct, names.arg = rownames(tabla_origen),
        las = 2, cex.names = 0.9, col = "steelblue",
        main = "Diferencia relativa entre origenes",
        ylab = "Rango de las medias / media global (%)")
par(op)

# ------------------------------------------------------------
# 6. Boxplots de las variables continuas por origen
# ------------------------------------------------------------

op <- par(mfrow = c(2, 2), mar = c(4, 4, 3, 1))
boxplot(consumo ~ origin, data = dat, col = colores_origen,
        main = "Consumo por origen", xlab = "", ylab = "Consumo (l/100km)")
boxplot(weight ~ origin, data = dat, col = colores_origen,
        main = "Peso por origen", xlab = "", ylab = "Peso (lb)")
boxplot(horse ~ origin, data = dat, col = colores_origen,
        main = "Potencia por origen", xlab = "", ylab = "Potencia (CV)")
boxplot(accel ~ origin, data = dat, col = colores_origen,
        main = "Aceleracion por origen", xlab = "", ylab = "Aceleracion (s)")
par(op)

# ------------------------------------------------------------
# 7. Correlaciones antes y despues de pasar mpg a litros/100km
# ------------------------------------------------------------
# Se calcula la misma matriz de correlaciones dos veces, con las
# mismas variables salvo una: primero con mpg ("antes" de la
# transformacion) y despues con consumo en litros/100km ("despues").
# Comparando ambas se ve el efecto practico de la transformacion
# explicada en el apartado 2, no solo sobre una pareja de variables
# sino sobre todas a la vez.

vars_antes   <- c("mpg", "engine", "horse", "weight", "accel", "cylinders")
vars_despues <- c("consumo", "engine", "horse", "weight", "accel", "cylinders")

cor_antes   <- cor(dat[, vars_antes])
cor_despues <- cor(dat[, vars_despues])

cat("\nCorrelaciones ANTES de la transformacion (con mpg):\n")
print(round(cor_antes, 2))

cat("\nCorrelaciones DESPUES de la transformacion (con consumo):\n")
print(round(cor_despues, 2))

if (requireNamespace("corrplot", quietly = TRUE)) {
  op <- par(mfrow = c(1, 2))
  corrplot::corrplot(cor_antes, method = "color", tl.cex = 0.7,
                      title = "Antes (mpg)", mar = c(0, 0, 1, 0))
  corrplot::corrplot(cor_despues, method = "color", tl.cex = 0.7,
                      title = "Despues (consumo)", mar = c(0, 0, 1, 0))
  par(op)
} else {
  op <- par(mfrow = c(1, 2))
  heatmap(cor_antes, symm = TRUE, main = "Antes (mpg)")
  heatmap(cor_despues, symm = TRUE, main = "Despues (consumo)")
  par(op)
}

# ------------------------------------------------------------
# 7 bis. Graficos pairs, antes y despues de la transformacion
# ------------------------------------------------------------
# pairs.panels(), del paquete "psych", dibuja en una sola figura el
# histograma de cada variable en la diagonal, los diagramas de
# dispersion por debajo (con una curva de suavizado) y el valor de
# la correlacion por encima. Si el paquete no esta instalado, se
# puede instalar una vez con:
#   install.packages("psych")
# Comparar los dos graficos deja ver, variable a variable, como la
# nube de puntos se endereza al pasar de mpg a consumo.

if (requireNamespace("psych", quietly = TRUE)) {
  psych::pairs.panels(dat[, vars_antes], main = "Antes de la transformacion (mpg)")
  psych::pairs.panels(dat[, vars_despues], main = "Despues de la transformacion (consumo)")
} else {
  # Alternativa sin paquetes adicionales.
  pairs(dat[, vars_antes], panel = panel.smooth, pch = 19, col = "grey40",
        main = "Antes de la transformacion (mpg)")
  pairs(dat[, vars_despues], panel = panel.smooth, pch = 19, col = "grey40",
        main = "Despues de la transformacion (consumo)")
}

# ------------------------------------------------------------
# 8. Diagramas de dispersion coloreados por origen
# ------------------------------------------------------------

color_origen <- colores_origen[as.numeric(dat$origin)]

op <- par(mfrow = c(1, 2), mar = c(4, 4, 3, 1))

plot(dat$weight, dat$consumo, col = color_origen, pch = 19,
     xlab = "Peso (lb)", ylab = "Consumo (l/100km)", main = "Peso vs consumo")
legend("topleft", legend = levels(dat$origin), col = colores_origen,
       pch = 19, bty = "n", cex = 0.8)

plot(dat$horse, dat$consumo, col = color_origen, pch = 19,
     xlab = "Potencia (CV)", ylab = "Consumo (l/100km)", main = "Potencia vs consumo")

par(op)
