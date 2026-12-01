library(tidyverse)
library(arm) # pour utiliser la fonction invlogit()

# Séance 12 : révision et régression logistique (SOLUTIONS)

# NOTE: Données : titanic.csv (passagers et équipage du Titanic)
#       Class : 1st, 2nd, 3rd, Crew; Sex : Male, Female; Age : Child, Adult;
#       Survived : 0 = n'a pas survécu, 1 = a survécu

# ---------------------------------------------------------------
# PARTIE 1 : Importer les données et créer des facteurs
# ---------------------------------------------------------------

# Q: 1. Importez titanic.csv (dossier donnees/base) dans un tableau `d`
#    et examinez-le avec glimpse(). Quelle est la classe de chaque
#    colonne? Quelle est notre variable réponse?

d <- read_csv("donnees/base/titanic.csv")
d |> glimpse()

# A: Class, Sex et Age sont <chr>; Survived est <dbl>.
#    2 201 lignes. La réponse est Survived (binaire : 0/1).

# Q: 2. AVANT d'exécuter du code : si on transforme toutes les colonnes
#    de type <chr> en facteurs avec as_factor(), quel sera le premier
#    niveau (la référence) de Class, de Sex et de Age? Pourquoi?

# HACK: Regardez les premières lignes du tableau.

# A: As_factor() suit l'ordre d'apparition. La première ligne
#    est 3rd, Male, Child : ce seront donc les trois références.

# Q: 3. Transformez les colonnes <chr> en facteurs avec un seul mutate(),
#    puis vérifiez les niveaux avec levels(). Votre prédiction était-elle
#    correcte? Quels niveaux obtiendrait-on avec factor() plutôt
#    qu'avec as_factor()?

d <- d |>
  mutate(across(where(is_character), as_factor))

levels(d$Class) # "3rd"  "1st"  "2nd"  "Crew"
levels(d$Sex) # "Male" "Female"
levels(d$Age) # "Child" "Adult"

# A: Avec factor(), l'ordre serait alphabétique :
#    1st, 2nd, 3rd, Crew; Female, Male; Adult, Child.

# NOTE: Dans les deux cas, la référence n'est pas un choix réfléchi :
#       il faut toujours vérifier avec levels().

# Q: 4. Faut-il aussi transformer Survived en facteur? Pourquoi?

# A: Non. En 0/1 numérique, la moyenne de Survived est la
#    proportion de survivants, ce qui est exactement ce qu'on veut
#    montrer dans les figures (stat_summary) et calculer avec summarize().
#    glm() accepte aussi une réponse 0/1 numérique.

# ---------------------------------------------------------------
# PARTIE 2 : Visualiser une réponse binaire (0/1)
# ---------------------------------------------------------------

# Q: 5. Essayez la figure suivante :
#    ggplot(data = d, aes(x = Class, y = Survived)) + geom_point()
#    Pourquoi cette figure ne nous apprend-elle presque rien?

ggplot(data = d, aes(x = Class, y = Survived)) +
  geom_point()

# A: Y ne prend que deux valeurs. Les 2 201 points se
#    superposent en huit points (4 classes × 2 valeurs) : on ne voit
#    ni combien de passagers il y a, ni la proportion de survivants.

# Q: 6. Créez une figure qui montre la proportion de survivants pour
#    chaque classe avec stat_summary(). Que représente l'axe y?
#    Pourquoi la moyenne d'une colonne de 0 et de 1 est-elle une proportion?

ggplot(data = d, aes(x = Class, y = Survived)) +
  stat_summary(fun.data = "mean_cl_boot") +
  theme_classic(base_size = 18) +
  labs(x = "Classe", y = "Proportion de survivants")

# A: Y est la proportion de survivants (avec un intervalle de
#    confiance à 95 %). La moyenne d'une colonne 0/1 est la somme des 1
#    divisée par le nombre de lignes : la proportion de 1.

# Q: 7. Ajoutez Sex à la figure (couleur ou facet_grid()). Décrivez le
#    patron. Que remarquez-vous au sujet de l'équipage (Crew)?

ggplot(data = d, aes(x = Class, y = Survived, color = Sex)) +
  stat_summary(fun.data = "mean_cl_boot") +
  theme_classic(base_size = 18) +
  labs(x = "Classe", y = "Proportion de survivants")

# A: Dans toutes les classes, les femmes survivent beaucoup plus
#    que les hommes. La 1re classe survit plus que les autres. Pour
#    l'équipage, l'intervalle des femmes est très large : il y a très
#    peu de femmes dans l'équipage (voir Q16).

# Q: 8. Calculez la proportion de survivants pour chaque classe avec
#    summarize(). Gardez ces valeurs : on les retrouvera dans le modèle.

d |>
  summarize(
    prop = mean(Survived),
    n = n(),
    .by = Class
  )

# A: 3rd 0,252; 1st 0,625; 2nd 0,414; Crew 0,240.

# ---------------------------------------------------------------
# PARTIE 3 : Un seul prédicteur (Class)
# ---------------------------------------------------------------

# Q: 9. Ajustez le modèle mod1 : Survived en fonction de Class.
#    Quel est le niveau de référence? Combien de coefficients obtient-on
#    en plus de l'intercept? Que compare chacun?

mod1 <- glm(Survived ~ Class, data = d, family = "binomial")
mod1 |> summary()

# A: La référence est 3rd (premier niveau, voir Q3). Trois
#    coefficients (4 niveaux - 1), qui comparent chacun une classe à la
#    3e classe : Class1st = 1,60 (p < 0,001), Class2nd = 0,74
#    (p < 0,001), ClassCrew = -0,07 (p = 0,56).

# Q: 10. Interprétez l'intercept en log-odds, puis convertissez-le en
#    probabilité avec invlogit(). Comparez avec vos résultats de Q8.

invlogit(-1.09) # 0,25

# A: Intercept = -1,09 : les log-odds de survie prévues pour un
#    passager de 3e classe. Valeur négative : probabilité < 0,5.
#    invlogit(-1.09) = 0,25, exactement la proportion observée en
#    3e classe.

# NOTE: Avec un seul prédicteur catégoriel, le modèle reproduit
#       les proportions observées de chaque groupe.

# Q: 11. Interprétez le coefficient Class1st. Quelle est la probabilité
#    prévue de survie en 1re classe? Calculez-la de deux façons :
#    (a) avec invlogit() et les coefficients;
#    (b) avec predict().
#    Ensuite, calculez avec predict() la probabilité prévue pour les
#    quatre classes d'un coup. Comparez avec la figure de Q6.

# A: Class1st = 1,60 (p < 0,001) : passer de la 3e à la
#    1re classe augmente les log-odds de survie de 1,60.

# (a)
invlogit(-1.09 + 1.60) # 0,62

# (b)
predict(
  mod1,
  newdata = tibble(Class = "1st"),
  type = "response"
) # 0,62 : la proportion observée en 1re classe (Q8)

predict(
  mod1,
  newdata = tibble(Class = c("1st", "2nd", "3rd", "Crew")),
  type = "response"
)

# A: 1st 0,62; 2nd 0,41; 3rd 0,25; Crew 0,24 : ce sont les
#    points de la figure de Q6.

# Q: 12. Les membres de l'équipage ont-ils survécu moins souvent que les
#    passagers de 3e classe? Et que ceux de 1re classe? mod1 ne répond
#    qu'à l'une de ces deux questions : laquelle?

# A: Mod1 compare Crew à 3rd : -0,07, p = 0,56. Aucune
#    différence significative. Pour comparer Crew à 1st, il faut que
#    1st devienne la référence.

# Q: 13. AVANT d'exécuter du code : si 1st devient la référence, quelles
#    seront les valeurs de l'intercept, de Class3rd et de ClassCrew?
#    Justifiez. Ensuite, changez la référence avec fct_relevel(),
#    ajustez de nouveau mod1 et vérifiez.

# A: L'intercept devient les log-odds de la 1re classe :
#    -1,09 + 1,60 = 0,51. Class3rd est la même différence dans l'autre
#    sens : -1,60. ClassCrew = Crew - 1st = -0,07 - 1,60 = -1,67.

d <- d |>
  mutate(Class = fct_relevel(Class, "1st"))

levels(d$Class) # "1st"  "3rd"  "2nd"  "Crew"

mod1 <- glm(Survived ~ Class, data = d, family = "binomial")
mod1 |> summary()

# A: Intercept = 0,51; Class3rd = -1,60; ClassCrew = -1,66
#    (p < 0,001) : l'équipage a des log-odds de survie beaucoup plus
#    basses que la 1re classe. (-1,67 à la main : arrondi.)

# Q: 14. Les probabilités prévues pour chaque classe changent-elles
#    avec la nouvelle référence? Pourquoi?

predict(
  mod1,
  newdata = tibble(Class = c("1st", "2nd", "3rd", "Crew")),
  type = "response"
) # 0,62; 0,41; 0,25; 0,24

# A: Non. C'est le même modèle; seule la comparaison affichée
#    change.

# NOTE: La référence détermine ce que représentent l'intercept et
#       les coefficients, pas les prédictions.

# ---------------------------------------------------------------
# PARTIE 4 : Plusieurs prédicteurs (Sex, Class et Age)
# ---------------------------------------------------------------

# Q: 15. On veut que l'intercept du modèle complet corresponde à un
#    homme adulte de 1re classe. Quelles références faut-il encore
#    changer? Pourquoi la référence créée par as_factor() pour Age
#    serait-elle un mauvais choix? Changez-la, puis ajustez mod2 :
#    Survived en fonction de Sex, Class et Age. Interprétez l'intercept
#    en log-odds, puis en probabilité.

d |> count(Age)

d <- d |>
  mutate(Age = fct_relevel(Age, "Adult"))

mod2 <- glm(Survived ~ Sex + Class + Age, data = d, family = "binomial")
mod2 |> summary()

# A: Male (Sex) et 1st (Class, Q13) sont déjà les références;
#    il reste Age. Avec as_factor(), la référence serait Child : un
#    groupe rare (109 sur 2 201), alors qu'on veut comparer à un adulte.
#    Intercept = -0,38 : les log-odds de survie prévues pour un homme
#    adulte de 1re classe.
invlogit(-0.38) # 0,41

# NOTE: Coefficients de mod2 (log-odds) :
#       (Intercept) -0,38 | SexFemale 2,42 | Class3rd -1,78 | Class2nd -1,02
#       ClassCrew -0,86 | AgeChild 1,06 (tous p < 0,01)

# Q: 16. Dans mod1, l'équipage et la 3e classe avaient des taux de survie
#    presque identiques. Comparez maintenant ClassCrew et Class3rd dans
#    mod2. Qu'est-ce qui a changé, et pourquoi?

# HACK: Calculez la proportion de survivants et le nombre de passagers
#       pour chaque combinaison de Class et de Sex.

d |>
  filter(Class %in% c("3rd", "Crew")) |>
  summarize(
    prop = mean(Survived),
    n = n(),
    .by = c(Class, Sex)
  )

# A: Dans mod1, Crew et 3rd semblaient identiques (0,24 et 0,25).
#    Mais comparons les hommes entre eux, puis les femmes entre elles :
#    hommes : 3rd 0,17, Crew 0,22; femmes : 3rd 0,46, Crew 0,87.
#    Dans les deux cas, l'équipage survit plus que la 3e classe!
#    Pourquoi alors des taux globaux identiques? Parce que l'équipage
#    est presque entièrement masculin (862 hommes, 23 femmes), et que les
#    hommes survivent peu. La 3e classe, elle, compte 196 femmes sur 706.
#    Le faible taux global de l'équipage vient donc surtout de son sexe,
#    pas de sa classe.
#    C'est ce que fait mod2 : comme Sex est dans le modèle, il compare
#    Crew et 3rd à sexe égal. ClassCrew (-0,86) est plus élevé que
#    Class3rd (-1,78) : l'écart est de 0,92 en log-odds en faveur de
#    l'équipage.

# NOTE: Les deux coefficients sont négatifs parce qu'ils sont comparés
#       à la 1re classe (la référence). Plus élevé = moins négatif.

# NOTE: Le modèle suppose que l'écart entre Crew et 3rd est le même
#       pour les hommes et pour les femmes; ce n'est pas tout à fait
#       vrai (voir les interactions, hors cours).

# Q: 17. Interprétez les coefficients de Sex et de Age dans mod2. Que
#    signifie « à valeurs égales des autres variables » ici?

# A: SexFemale = 2,42 (p < 0,001) : à classe et âge égaux, être
#    une femme plutôt qu'un homme augmente les log-odds de survie de 2,42.
#    AgeChild = 1,06 (p < 0,001) : à sexe et classe égaux, être un enfant
#    plutôt qu'un adulte augmente les log-odds de survie de 1,06.
#    Autrement dit, on compare deux passagers qui ne diffèrent que par
#    une seule variable.

# HACK: En cotes, exp(1.06) = 2,89 : les cotes de survie d'un enfant
#       sont environ trois fois celles d'un adulte.

exp(1.06)

# Q: 18. Sur papier (sans R!) : avec les coefficients de mod2,
#    calculez les log-odds de survie de Jack (homme, adulte, 3e classe)
#    et de Rose (femme, adulte, 1re classe). Ensuite, vérifiez avec
#    predict(), puis convertissez en probabilités.

# A:
#    Jack : intercept + Class3rd = -0,38 + (-1,78) = -2,16
#    (R donne -2,15 : la différence vient de l'arrondi des coefficients.)
#    Rose : intercept + SexFemale = -0,38 + 2,42 = 2,04

# HACK: Homme, adulte et 1re classe sont des références : rien à
#       ajouter pour ces variables.

jack_rose <- tibble(
  Sex = c("Male", "Female"),
  Class = c("3rd", "1st"),
  Age = c("Adult", "Adult")
)

predict(mod2, newdata = jack_rose) # -2,15 et 2,04 (log-odds)
predict(mod2, newdata = jack_rose, type = "response") # 0,10 et 0,89

# Q: 19. Que donne predict() si on omet type = "response"? Comment
#    passer de ce résultat à une probabilité?

# A: Sans type = "response", predict() donne des log-odds
#    (Q18 : -2,15 et 2,04). Pour obtenir une probabilité, on applique
#    invlogit().

# HACK: invlogit(x) = exp(x) / (1 + exp(x)), où x = log-odds.

invlogit(c(-2.15, 2.04)) # 0,10 et 0,88

# Q: 20. Créez un tableau avec toutes les combinaisons de Sex, Class et
#    Age (expand_grid()), ajoutez la probabilité prévue par mod2 et
#    faites une figure (x = Class, y = probabilité, couleur = Sex,
#    un panneau par Age). Une de ces combinaisons n'existe pas dans
#    les données : laquelle? Que penser de sa prédiction?

profils <- expand_grid(
  Sex = c("Male", "Female"),
  Class = c("1st", "2nd", "3rd", "Crew"),
  Age = c("Adult", "Child")
)

profils <- profils |>
  mutate(P = predict(mod2, newdata = profils, type = "response"))

profils

ggplot(data = profils, aes(x = Class, y = P, color = Sex)) +
  geom_point(size = 4) +
  stat_summary(geom = "line", aes(group = Sex), linetype = "dashed") +
  facet_grid(~Age) +
  theme_classic(base_size = 18) +
  labs(x = "Classe", y = "Probabilité prévue de survie") +
  theme(legend.position = "top")

d |> count(Class, Age)

# A: Il n'y a aucun enfant dans l'équipage (Crew, Child).
#    Le modèle prédit quand même une probabilité (homme : 0,46;
#    femme : 0,90), parce qu'il additionne l'effet de Crew et celui de
#    Child, estimés séparément. Cette prédiction n'est appuyée par
#    aucune donnée : il ne faut pas l'interpréter.

# Q: 20b. Discussion : données ou prédictions?
#    (a) Le modèle peut-il prédire une combinaison qu'il n'a jamais vue?
#    D'où vient la probabilité prévue pour un garçon membre de l'équipage?
#    Calculez ses log-odds à la main avec les coefficients de mod2.
#    (b) Comment vérifier, avant d'interpréter une prédiction, qu'elle
#    repose sur des données?

# A:
#    (a) Oui : le modèle additionne des effets estimés sur d'autres
#    passagers. L'effet de Crew vient des adultes de l'équipage; l'effet
#    de Child vient des enfants passagers. Log-odds du garçon de
#    l'équipage : -0,38 + (-0,86) + 1,06 = -0,18, soit invlogit(-0.18)
#    = 0,46. Le modèle suppose que l'effet de l'âge est le même dans
#    toutes les classes : c'est une hypothèse, pas une observation.
#    (b) Compter les observations derrière chaque combinaison (count()),
#    comme ci-dessus.

# NOTE: Une prédiction pour une combinaison vide (ou presque vide) est
#       une extrapolation : elle reflète les hypothèses du modèle, pas
#       les données.

invlogit(-0.38 - 0.86 + 1.06) # 0,46

# ---------------------------------------------------------------
# PARTIE 5 : Rapporter les résultats
# ---------------------------------------------------------------

# Q: 21. Rédigez une phrase qui rapporte l'effet de Sex dans mod2
#    (estimation, valeur p, interprétation), comme dans les diapos.

# A: (exemple) Le sexe a un effet significatif sur la survie
#    (β̂ = 2,42, p < 0,001) : à classe et âge égaux, les log-odds de
#    survie d'une femme sont 2,42 plus élevées que celles d'un homme.
#    Autrement dit, ses cotes de survie sont environ 11 fois plus
#    élevées (exp(2.42) = 11,2). Pour un adulte de 1re classe, la
#    probabilité prévue passe de 0,41 (homme) à 0,89 (femme).
