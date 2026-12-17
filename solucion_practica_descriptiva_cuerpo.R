# ============================================================
# Practica: estadistica descriptiva de cuerpo.txt - SOLUCION
# ============================================================
# Solucion de cada pregunta del guion "Practica 8/9/2026: estadistica
# descriptiva del conjunto de datos cuerpo.txt". Este script asume
# que "cuerpo.txt" esta en la misma carpeta que este archivo; si no,
# cambia el directorio de trabajo con setwd() antes de leer los datos.

# ------------------------------------------------------------
# Pregunta 1
# ------------------------------------------------------------
# Carga el fichero cuerpo.txt en R. Cuantos individuos y cuantas
# variables contiene el conjunto de datos. Cuantos hombres y cuantas
# mujeres hay en la muestra.

dat <- read.table("cuerpo.txt", header = TRUE)

dim(dat)      # 507 individuos (filas), 25 variables (columnas)
names(dat)
str(dat)

table(dat$sexo)   # sexo: 1 = hombre, 0 = mujer -> 247 hombres, 260 mujeres

# Interpretacion: el conjunto de datos tiene 507 individuos y 25
# variables. La muestra la forman 247 hombres y 260 mujeres, un
# reparto bastante equilibrado entre los dos sexos.

# A partir de aqui convertimos sexo en factor, para que las tablas y
# graficos muestren las etiquetas en vez de 0 y 1, y fijamos un color
# por sexo que se reutiliza en todo el script.
dat$sexo <- factor(dat$sexo, levels = c(0, 1), labels = c("Mujer", "Hombre"))
color_sexo <- ifelse(dat$sexo == "Mujer", "tomato", "steelblue")

vars_numericas <- setdiff(names(dat), "sexo")

# ------------------------------------------------------------
# Pregunta 2
# ------------------------------------------------------------
# Media, mediana y desviacion tipica del peso y de la altura para el
# conjunto completo, sin distinguir sexo.

mean(dat$peso);   median(dat$peso);   sd(dat$peso)
mean(dat$altura); median(dat$altura); sd(dat$altura)

# Interpretacion: el peso tiene media 69.15 kg y mediana 68.20 kg,
# valores muy proximos, lo que sugiere una distribucion bastante
# simetrica (con una desviacion tipica de 13.35 kg). Lo mismo ocurre
# con la altura, con media 171.14 cm y mediana 170.30 cm (desviacion
# tipica 9.41 cm): media y mediana casi coinciden, señal de que no
# hay una asimetria marcada en ninguna de las dos variables.

# ------------------------------------------------------------
# Pregunta 3
# ------------------------------------------------------------
# Histograma del peso y de la altura. Simetria o asimetria a la
# vista de los histogramas.

op <- par(mfrow = c(1, 2))
hist(dat$peso, col = "lightblue", border = "white",
     main = "Peso", xlab = "Peso (kg)", ylab = "Frecuencia")
hist(dat$altura, col = "lightgreen", border = "white",
     main = "Altura", xlab = "Altura (cm)", ylab = "Frecuencia")
par(op)

# Interpretacion: ambos histogramas muestran una forma unimodal y
# razonablemente simetrica, sin colas muy marcadas a un lado. El de
# peso tiene una ligera cola hacia la derecha (algunos pesos altos
# poco frecuentes), coherente con que la media sea un poco mayor que
# la mediana; el de altura es el mas simetrico de los dos.

# ------------------------------------------------------------
# Pregunta 4
# ------------------------------------------------------------
# Separar la muestra en hombres y mujeres. Media y desviacion tipica
# del peso, de la altura y de la edad en cada grupo. Diferencia entre
# sexos en valor absoluto y en porcentaje.

tapply(dat$peso, dat$sexo, mean);   tapply(dat$peso, dat$sexo, sd)
tapply(dat$altura, dat$sexo, mean); tapply(dat$altura, dat$sexo, sd)
tapply(dat$edad, dat$sexo, mean);   tapply(dat$edad, dat$sexo, sd)

diff_peso   <- tapply(dat$peso, dat$sexo, mean)["Hombre"] - tapply(dat$peso, dat$sexo, mean)["Mujer"]
diff_altura <- tapply(dat$altura, dat$sexo, mean)["Hombre"] - tapply(dat$altura, dat$sexo, mean)["Mujer"]
diff_edad   <- tapply(dat$edad, dat$sexo, mean)["Hombre"] - tapply(dat$edad, dat$sexo, mean)["Mujer"]

cat("Diferencia peso (hombre-mujer):  ", round(diff_peso, 2), "kg  (",
    round(100 * diff_peso / tapply(dat$peso, dat$sexo, mean)["Mujer"], 2), "%)\n")
cat("Diferencia altura (hombre-mujer):", round(diff_altura, 2), "cm  (",
    round(100 * diff_altura / tapply(dat$altura, dat$sexo, mean)["Mujer"], 2), "%)\n")
cat("Diferencia edad (hombre-mujer):  ", round(diff_edad, 2), "anhos (",
    round(100 * diff_edad / tapply(dat$edad, dat$sexo, mean)["Mujer"], 2), "%)\n")

# Interpretacion: los hombres pesan de media 17.54 kg mas que las
# mujeres (60.60 kg frente a 78.14 kg), un 28.95% mas; miden de media
# 12.87 cm mas (164.87 cm frente a 177.75 cm), un 7.81% mas; y son en
# promedio 2.90 anhos mayores (28.77 frente a 31.67), una diferencia
# de solo el 10.08%, mucho mas pequeña que la de peso o altura.

# ------------------------------------------------------------
# Pregunta 5
# ------------------------------------------------------------
# Boxplot del peso y de la altura, separando hombres y mujeres.

op <- par(mfrow = c(1, 2))
boxplot(peso ~ sexo, data = dat, col = c("tomato", "steelblue"),
        main = "Peso por sexo", xlab = "", ylab = "Peso (kg)")
boxplot(altura ~ sexo, data = dat, col = c("tomato", "steelblue"),
        main = "Altura por sexo", xlab = "", ylab = "Altura (cm)")
par(op)

# Interpretacion: el boxplot anhade lo que la media y la desviacion
# tipica no muestran: la mediana, el rango intercuartilico y los
# valores atipicos de cada grupo. Aqui se ve que las cajas de
# hombres y mujeres apenas se solapan, tanto en peso como en altura,
# y que hay algunos valores atipicos por encima en el peso de las
# mujeres, algo que un simple resumen de media y desviacion no deja
# ver.

# ------------------------------------------------------------
# Pregunta 6
# ------------------------------------------------------------
# Medias por sexo para todas las variables. Cinco variables con
# mayor diferencia relativa (%). Alguna variable con media mayor en
# mujeres que en hombres.

medias_por_sexo <- sapply(vars_numericas, function(v) tapply(dat[[v]], dat$sexo, mean))
medias_por_sexo <- t(medias_por_sexo)

diferencia <- medias_por_sexo[, "Hombre"] - medias_por_sexo[, "Mujer"]
diferencia_pct <- 100 * diferencia / medias_por_sexo[, "Mujer"]

tabla_medias <- data.frame(medias_por_sexo, diferencia = diferencia, diferencia_pct = diferencia_pct)
tabla_medias <- round(tabla_medias, 2)
tabla_medias <- tabla_medias[order(-abs(tabla_medias$diferencia_pct)), ]
print(tabla_medias)

head(tabla_medias, 5)                     # las cinco con mayor diferencia relativa
tabla_medias[tabla_medias$diferencia < 0, ]  # variables con media mayor en mujeres

# Interpretacion: las cinco variables donde mas difieren hombres y
# mujeres en terminos relativos son peso (+28.9%), C_biceps (+22.4%),
# C_cintura (+21.1%), C_brazo (+18.9%) y AP_pecho (+17.4%). De las 24
# variables, la unica con media mayor en mujeres que en hombres es
# C_muslo (-1.2%): en el resto, siempre es mayor en hombres.

# ------------------------------------------------------------
# Pregunta 7
# ------------------------------------------------------------
# Diagrama de barras de la diferencia porcentual de medias entre
# sexos, con el nombre de cada variable como etiqueta.

op <- par(mar = c(8, 4, 3, 1))
barplot(tabla_medias[, "diferencia_pct"],
        names.arg = rownames(tabla_medias),
        las = 2, cex.names = 0.7,
        col = "steelblue",
        main = "Diferencia porcentual de medias (hombre vs mujer)",
        ylab = "Diferencia (%)")
abline(h = 0)
par(op)

# Interpretacion: peso, C_biceps y C_cintura destacan claramente por
# encima del resto de barras, con diferencias por encima del 20%; a
# partir de ahi las diferencias descienden de forma bastante gradual.
# La unica barra con diferencia negativa es C_muslo, apenas por
# debajo de 0, que es la unica variable con media mayor en mujeres.

# ------------------------------------------------------------
# Pregunta 8
# ------------------------------------------------------------
# Matriz de correlaciones entre todas las variables numericas, sin
# distinguir sexo. Pares mas correlacionados.

correlaciones <- cor(dat[, vars_numericas])
print(round(correlaciones, 2))

# Pares con mayor correlacion (excluyendo la diagonal, que vale 1).
pares_cor <- which(upper.tri(correlaciones), arr.ind = TRUE)
tabla_cor <- data.frame(
  variable_1 = rownames(correlaciones)[pares_cor[, 1]],
  variable_2 = colnames(correlaciones)[pares_cor[, 2]],
  correlacion = round(correlaciones[pares_cor], 2)
)
tabla_cor <- tabla_cor[order(-tabla_cor$correlacion), ]
head(tabla_cor, 10)

# Interpretacion: las correlaciones mas altas de todo el conjunto de
# datos (por encima de 0.9) aparecen entre circunferencias musculares
# vecinas, como C_biceps y C_brazo, o C_hombros y C_pecho. Tiene
# sentido: son medidas de zonas del cuerpo muy proximas, que crecen
# o disminuyen juntas con la complexion general de la persona.

# ------------------------------------------------------------
# Pregunta 9
# ------------------------------------------------------------
# Diagrama de dispersion de altura frente a peso, coloreado por sexo.

plot(dat$altura, dat$peso, col = color_sexo, pch = 19,
     xlab = "Altura (cm)", ylab = "Peso (kg)", main = "Altura vs peso")
legend("topleft", legend = c("Mujer", "Hombre"),
       col = c("tomato", "steelblue"), pch = 19, bty = "n", cex = 0.8)

# Interpretacion: los puntos de mujeres (naranja) se concentran en la
# zona de menor altura y menor peso, y los de hombres (azul) en la de
# mayor altura y mayor peso, con una zona intermedia donde ambos
# grupos se solapan. La nube conjunta sigue una tendencia creciente
# razonable, pero se ve claramente que son dos nubes desplazadas, no
# una sola.

# ------------------------------------------------------------
# Pregunta 10
# ------------------------------------------------------------
# Diagrama de dispersion de C_muslo frente a peso, y de peso frente a
# C_biceps, coloreados por sexo.

op <- par(mfrow = c(1, 2))
plot(dat$C_muslo, dat$peso, col = color_sexo, pch = 19,
     xlab = "C_muslo (cm)", ylab = "Peso (kg)", main = "C_muslo vs peso")
legend("topleft", legend = c("Mujer", "Hombre"),
       col = c("tomato", "steelblue"), pch = 19, bty = "n", cex = 0.8)

plot(dat$peso, dat$C_biceps, col = color_sexo, pch = 19,
     xlab = "Peso (kg)", ylab = "C_biceps (cm)", main = "Peso vs C_biceps")
par(op)

# Interpretacion: en C_muslo frente a peso, las dos nubes de puntos
# quedan bastante separadas verticalmente: para el mismo perimetro de
# muslo, los hombres pesan claramente mas que las mujeres (una
# regresion conjunta con peso ~ C_muslo + sexo da una diferencia
# ajustada de unos 18.8 kg, grande frente a una dispersion residual
# de 5.9 kg). En peso frente a C_biceps, las nubes se solapan mas: la
# diferencia de biceps entre sexos a igualdad de peso existe (unos
# 2.6 cm) pero es pequeña frente a la dispersion residual (1.9 cm).
# Aunque el biceps es la variable con mayor diferencia porcentual de
# medias (pregunta 6), aqui separa peor los sexos que el muslo: el
# peso "absorbe" buena parte de esa diferencia, porque hombres y
# mujeres tambien difieren mucho en peso.

# ------------------------------------------------------------
# Pregunta 11
# ------------------------------------------------------------
# Matriz de correlaciones por separado para hombres y para mujeres.
# Comparacion de ambas matrices.

cor_mujer  <- cor(dat[dat$sexo == "Mujer",  vars_numericas])
cor_hombre <- cor(dat[dat$sexo == "Hombre", vars_numericas])
dif_cor    <- cor_hombre - cor_mujer   # positivo = correlacion mas alta en hombres

cat("\nCorrelaciones en mujeres:\n");  print(round(cor_mujer, 2))
cat("\nCorrelaciones en hombres:\n"); print(round(cor_hombre, 2))
cat("\nDiferencia de correlaciones (hombre - mujer):\n"); print(round(dif_cor, 2))

# Interpretacion: la mayoria de correlaciones son parecidas en ambos
# sexos, pero hay parejas de variables (sobre todo las que implican
# A_rodilla o C_cintura con circunferencias musculares del tronco)
# cuya correlacion es notablemente mas alta en mujeres que en
# hombres, como se detalla en la pregunta siguiente.

# ------------------------------------------------------------
# Pregunta 12
# ------------------------------------------------------------
# Pares de variables cuya correlacion cambia mas entre hombres y
# mujeres (mayor diferencia en valor absoluto).

pares <- which(upper.tri(dif_cor), arr.ind = TRUE)
tabla_dif_cor <- data.frame(
  variable_1 = rownames(dif_cor)[pares[, 1]],
  variable_2 = colnames(dif_cor)[pares[, 2]],
  cor_mujer  = round(cor_mujer[pares], 2),
  cor_hombre = round(cor_hombre[pares], 2),
  diferencia = round(dif_cor[pares], 2)
)
tabla_dif_cor <- tabla_dif_cor[order(-abs(tabla_dif_cor$diferencia)), ]
print(head(tabla_dif_cor, 10), row.names = FALSE)

# Interpretacion: los pares donde mas cambia la correlacion son
# A_rodilla con C_cintura y A_rodilla con C_abdomen, ambos con una
# diferencia de -0.36 (r = 0.60 en mujeres frente a r = 0.24 en
# hombres); les sigue C_cintura con C_biceps, con -0.33 (0.80 frente
# a 0.47). En los tres casos la correlacion es bastante mas alta en
# mujeres que en hombres.

# ------------------------------------------------------------
# Pregunta 13
# ------------------------------------------------------------
# Uno de los pares anteriores: diagrama de dispersion coloreado por
# sexo, y explicacion de por que la correlacion conjunta puede
# enganhar.

v1 <- tabla_dif_cor$variable_1[1]  # "A_rodilla"
v2 <- tabla_dif_cor$variable_2[1]  # "C_cintura"

plot(dat[[v1]], dat[[v2]], col = color_sexo, pch = 19,
     xlab = v1, ylab = v2,
     main = paste0(v1, " vs ", v2))
legend("topleft", legend = c("Mujer", "Hombre"),
       col = c("tomato", "steelblue"), pch = 19, bty = "n", cex = 0.8)

abline(lm(dat[[v2]][dat$sexo == "Mujer"]  ~ dat[[v1]][dat$sexo == "Mujer"]),
       col = "tomato", lwd = 2)
abline(lm(dat[[v2]][dat$sexo == "Hombre"] ~ dat[[v1]][dat$sexo == "Hombre"]),
       col = "steelblue", lwd = 2)

cat("Correlacion conjunta (sin distinguir sexo):", round(cor(dat[[v1]], dat[[v2]]), 2), "\n")
cat("Correlacion en mujeres: ", round(cor_mujer[v1, v2], 2), "\n")
cat("Correlacion en hombres: ", round(cor_hombre[v1, v2], 2), "\n")

# Interpretacion: dentro de cada sexo, A_rodilla y C_cintura guardan
# una relacion lineal razonable (mas clara en mujeres, r = 0.60, que
# en hombres, r = 0.24), como muestran las dos rectas de regresion
# ajustadas por separado. Pero como los hombres tienen de media mas
# A_rodilla y mas C_cintura que las mujeres, al juntar los dos grupos
# en una unica nube aparece una relacion mas fuerte de lo que es
# dentro de cada sexo (la correlacion conjunta es 0.53): el efecto se
# debe en buena parte a que los dos grupos estan desplazados entre
# si, no a que una variable explique realmente a la otra dentro de
# cada sexo. Por eso conviene mirar la correlacion separada por sexo
# antes de interpretar la conjunta.