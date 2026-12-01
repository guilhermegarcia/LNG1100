rm(list = ls()) # Vider l'environnement
# ==============================================
# PRATIQUE
# ==============================================
# @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
# Question 1
library(tidyverse)
# a.
rc <- read_csv("donnees/base/rClauseData.csv")
rc |> glimpse() # explorez les données

rc <- rc |>
  filter(Type != "Filler") |>
  mutate(across(where(is_character), as_factor))

# b.
ggplot(data = rc, aes(x = L1, y = RT)) +
  stat_summary(geom = "bar", alpha = 0.5, color = "black") +
  stat_summary()

# c.
fit1 <- lm(RT ~ L1, data = rc)
fit2 <- glm(L1 ~ RT, data = rc, family = "binomial")
summary(fit1)
summary(fit2)
# Il est plus intuitif de créer une nouvelle variable :
rc <- rc |>
  mutate(Anglais = if_else(L1 == "English", 1, 0))
fit2 <- glm(Anglais ~ RT, data = rc, family = "binomial")
summary(fit2)
# Maintenant, on sait que le modèle prédit les log odds
# que la L1 soit l'anglais (plus transparent). Notez que le
# signe de RT est inversé par rapport au premier modèle
# (qui prédisait Spanish, le 2e niveau de L1) : plus le temps
# de réaction est long, moins la L1 a de chances d'être l'anglais.
# Les régressions confirment un effet de L1 sur TR ainsi
# qu'un effet de TR sur L1. Interprétez-les en ajoutant
# les betas, les intervalles de confiance, et les valeurs
# p des effets en question.

# @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
# Question 2
# a.
# Il faut que notre axe y soit Response. Toutefois,
# la variable est catégorielle (binaire) actuellement.
# Transformons-la!
# Prenons High comme référence.
rc <- rc |>
  mutate(High = if_else(Response == "High", 1, 0))

# Voici une figure qui peut certainement être
# améliorée :)
ggplot(data = rc, aes(x = Condition, y = High, fill = L1)) +
  stat_summary(
    geom = "bar", alpha = 0.5,
    position = position_dodge(width = 0.9)
  ) +
  stat_summary(position = position_dodge(width = 0.9))

# b.
fit3 <- glm(High ~ Condition + L1, data = rc, family = "binomial")
summary(fit3)
confint(fit3)

# Les deux variables ont un effet significatif sur les choix
# des participants. Les niveaux de référence (notre intercept)
# sont NoBreak (Condition) et English (L1).
# L'intercept a un effet négatif et significatif
# (β̂ = -0,53, IC à 95 % = [-0,85, -0,22], p = 0,001).
# Cela veut dire que dans une phrase sans pause (la condition neutre),
# les anglophones ont tendance à privilégier une interprétation
# Low : des log-odds négatifs correspondent à P(High) < 50 %
# (plogis(-0,53) = 0,37).
# Dans la condition High, on constate un effet positif
# (β̂ = 0,74, IC à 95 % = [0,38, 1,11], p < 0,001).
# On trouve l'effet contraire dans la condition Low
# (β̂ = -1,01, IC à 95 % = [-1,36, -0,66], p < 0,0001). On voit donc
# que les conditions High et Low produisent des résultats plus extrêmes
# par rapport au niveau de référence (NoBreak).
# Finalement, on constate un effet de L1, où les hispanophones
# préfèrent High plus que les anglophones (β̂ = 1,40,
# IC à 95 % = [1,09, 1,72], p < 0,0001). Conclusion : oui, la pause semble
# avoir un effet dans les données.

# @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
# Question 3
# a.
fb <- read_csv("donnees/base/feedbackData.csv")

# b.
fb <- fb |>
  dplyr::select(-c(task_B1:task_B5)) |>
  pivot_longer(
    names_to = "Tache",
    values_to = "Note",
    cols = task_A1:task_A5
  ) |>
  mutate(Recast = if_else(Feedback == "Recast", 1, 0))

# Ensuite, créons une figure :
ggplot(data = fb, aes(y = Note, x = Recast |> as_factor())) +
  stat_summary() +
  theme_minimal(base_size = 13) +
  scale_x_discrete(labels = c(
    "0" = "Correction explicite",
    "1" = "Reformulation"
  )) +
  labs(x = "Rétroaction")

# Finalement, notre modèle :
fit4 <- glm(Recast ~ Note, data = fb, family = "binomial")
summary(fit4)
# La réponse :
predict(fit4, newdata = tibble(Note = 90), type = "response")
# Oui, P(recast = 1 | note = 90) = 0.62


# ==============================================
# PRATIQUE FINALE
# ==============================================
rm(list = ls()) # Vider l'environnement

# @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
# Question 1
# a. 3
# b. On ne peut pas le savoir. Les degrés de liberté F(2, 57)
# nous donnent le nombre de participants (57 + 3 = 60),
# pas le nombre de questions du questionnaire.
# c. H0 = les trois groupes sont identiques par rapport
# à leur performance moyenne
# d. ANOVA
# e. Oui : p < 0,05
# f. Non.
# g. Il n'y a pas de groupe de contrôle. Donc,
# on n'est pas capable de savoir se l'amélioration
# dans la performance des participants n'est pas
# identique à celle d'une méthode traditionnel (!).
# Effectivement, il est difficile d'évaluer la question
# de recherche... ce n'est pas une bonne étude :)

# @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
# Question 2
# Facteur A = 3 niveaux (ddl = 2); facteur B = 2 niveaux (ddl = 1).
# Observations totales = somme des ddl + 1 = 2 + 1 + 92 + 1 = 96

# @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
# Question 3
# Moyenne des carrés = somme des carrés / ddl
# F = Moyenne des carrés du facteur / moyenne des
# carrés des résiduelles (3,034 / 0,334 ~ 9,073)

# @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
# Question 4
load("donnees/base/phonetique.RData")
# Les classes sont correctes : on voit des
# facteurs au lieu des chr. Le format RData
# enregistre les métadonnées. Donc, si vous
# changez des classes avant d'enregistrer le
# fichier sous le format RData, vous aurez pas
# besoin de le faire à nouveau lorsque vous importez
# le fichier plus tard. Il y a d'autres avantages aussi.

# a.
# Il faut calculer l'amélioration à partir des tests.
# Donc, on commence par une nouvelle colonne :
phon <- phon |>
  mutate(Diff = Post - Pre)
# Cette colonne quantifie la différence entre les tests.
# Effectivement, elle nous donne l'apprentissage des
# participants.
ggplot(data = phon, aes(x = Condition, y = Diff)) +
  stat_summary() +
  stat_summary(geom = "bar", alpha = 0.3, color = "black") +
  facet_grid(Compétence ~ L1)
# Vous verrez qu'il est plus facile de visualiser les patrons
# si on ajoute des barres. Veuillez noter que les langues
# sont ordonnées « danois, portugais, espagnol ». Cet ordre
# n'est pas alphabétique : j'ai changé l'ordre moi-même avant d'enregistrer le fichier, et
# parce qu'on utilise le format RData, l'information sur l'ordre
# reste là.
# Observez la figure : la méthode semble avoir un effet
# très clair. Confirmons-le maintenant.

# b.
# Voici le modèle :
fit1 <- lm(Diff ~ L1 + Compétence + Condition, data = phon)
summary(fit1)
# Coefficients:
#                     Estimate Std. Error t value Pr(>|t|)
# (Intercept)           4.7339     0.7381   6.414 1.88e-09 ***
# L1portugais           0.8588     0.7614   1.128    0.261
# L1espagnol           -4.6410     0.7641  -6.074 1.04e-08 ***
# CompétenceAdv         1.3500     0.6234   2.166    0.032 *
# Conditionphonétique   7.7557     0.6318  12.275  < 2e-16 ***

# confint(fit1)
#                          2.5 %    97.5 %
# (Intercept)          3.2751907  6.192700
# L1portugais         -0.6461588  2.363720
# L1espagnol          -6.1512305 -3.130751
# CompétenceAdv        0.1178855  2.582068
# Conditionphonétique  6.5069746  9.004454

# La méthode a un effet clair (β̂ = 7,76, IC à 95 % = [6,51, 9,00], p < 0,0001).
# Examinez les autres effets dans le modèle. Veuillez noter
# que dans notre cours on ignore les interactions.
# Vous pouvez comparer le coefficient de détermination du
# modèle en question avec celui d'un modèle sans L1, par exemple.

# @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
# Question 5
# a.
Titanic <- read_csv("donnees/base/titanic.csv")
fit2 <- glm(Survived ~ Class + Sex + Age, data = Titanic, family = "binomial")
summary(fit2)
# b.
# Homme, 2e classe, adulte ~ 20 %
predict(fit2,
  newdata = tibble(
    Sex = "Male",
    Class = "2nd",
    Age = "Adult"
  ),
  type = "response"
)

# Femme, 2e classe, adulte ~ 74 %
predict(fit2,
  newdata = tibble(
    Sex = "Female",
    Class = "2nd",
    Age = "Adult"
  ),
  type = "response"
)

# c.
# Voici une façon de créer un tableau
# avec toutes les combinaisons dans nos données :
newdata <- expand.grid(
  Class = c("1st", "2nd", "3rd", "Crew"),
  Sex = rep(c("Male", "Female")),
  Age = c("Child", "Adult")
) |>
  as_tibble()

# Vérifiez newdata maintenant :
newdata

# Ensuite, on utilise ce tableau dans la fonction
# predict() :
newdata <- newdata |>
  mutate(pred = predict(fit2, newdata, type = "response"))

# Finalement, on ordonne les résultats selon la probabilité
# de survie :
newdata |> arrange(desc(pred))
