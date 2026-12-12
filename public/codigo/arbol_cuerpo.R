# Lectura de datos
dat <- read.table("cuerpo.txt",header=T)
dat$sexo = factor(dat$sexo, labels = c("Mujer","Hombre"))

library(rpart)
library(rpart.plot)

set.seed(2026)
t1 = rpart(peso ~ ., data = dat, cp=0.001)
rpart.plot(t1)
plotcp(t1)
printcp(t1)

## Selección de cp
tab = t1$cptable
xe = tab[,"xerror"]; xs = tab[,"xstd"]
im = which.min(xe);  
(umbral = xe[im] + xs[im]);  
i1 = which(xe <= umbral)[1]
(cpsel = tab[i1, "CP"])
########################

t2 = prune(t1, cp = tab[i1, "CP"])
rpart.plot(t2)
printcp(t2)




