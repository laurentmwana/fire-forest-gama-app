# 🔥 FireForest - Simulation d'Incendie Forestier

## Description

**FireForest** est un modele de simulation multi-agents developpe avec la plateforme **GAMA**. Il modelise la propagation d'un incendie dans un ecosysteme forestier heterogene en prenant en compte de multiples facteurs environnementaux :

- Types de vegetation (herbe, arbuste, arbre jeune, arbre mature)
- Humidite du sol et de la vegetation
- Direction et force du vent
- Transfert de chaleur entre cellules voisines
- Dynamique temporelle (combustion, refroidissement, extinction)

---

## Objectifs du projet

Ce projet a ete realise dans le cadre du **Master Data Sciences & AI** (M1). Il vise a :

1. Modeliser la dynamique complexe d'un incendie forestier
2. Simuler l'interaction entre facteurs environnementaux et propagation du feu
3. Visualiser en temps reel l'evolution de l'incendie
4. Analyser les conditions de transition vers un incendie incontrolable
5. Identifier les zones critiques et l'impact des parametres

---

## Structure du modele

### Etats d'une cellule

| Etat | Nom | Description | Couleur |
|------|-----|-------------|---------|
| 0 | Intact | Vegetation normale | Vert |
| 2 | En feu | Combustion active (120°C) | Orange |
| 3 | Braise | Fin de combustion | Rouge |
| 4 | Brule | Zone calcinee | Noir |

### Types de vegetation

| Type | Probabilite | Combustible | Duree de combustion |
|------|-------------|-------------|---------------------|
| Herbe | 30% | 1.0 | 3-4 cycles |
| Arbuste | 30% | 2.0 | 6-7 cycles |
| Arbre jeune | 25% | 3.0 | 10 cycles |
| Arbre mature | 15% | 5.0 | 16-17 cycles |

### Parametres globaux

```
propagation_base = 0.25    // Probabilite de base (25%)
force_vent = 0.5           // Effet du vent (+50%)
direction_vent = {1,0}     // Vent vers l'est
```

---

## Mecanismes de propagation

### Formule de probabilite d'ignition

```
P = P_base x (1 - humidite_voisin) + bonus_vegetation + bonus_vent
```

### Facteurs influencant la propagation

1. **Humidite** (facteur multiplicatif) :
   - 0% : x1.00 (maximum)
   - 50% : x0.50
   - 80% : x0.20

2. **Type de vegetation** :
   - Herbe : +0.30
   - Arbre mature : -0.10

3. **Vent** (angle < 45°) : +0.50

### Dynamique de combustion

Chaque cycle :
- Temperature diminue de 10°C
- Combustible diminue de 0.3
- Extinction quand T < 40°C OU combustible <= 0

---

## Installation et execution

### Prerequis

- **GAMA Platform** 1.8+ (telechargement : https://gama-platform.org/)
- Java 11 ou superieur

### Installation

1. Telechargez le fichier `FireForest.gaml`
2. Ouvrez GAMA Platform
3. Importez le modele :
   - File -> Import -> GAMA Project -> selectionnez le dossier contenant le fichier
   - Ou creez un nouveau modele et copiez-collez le code

### Execution

1. Dans l'onglet "Experiments", double-cliquez sur `FireForest`
2. Cliquez sur "Run"
3. Observez la simulation en temps reel

### Controles de l'interface

- Start/Pause : Lancer/Mettre en pause
- Step : Avancer cycle par cycle
- Reload : Reinitialiser la simulation
- Speed : Ajuster la vitesse d'execution

---

## Visualisation

### Carte de la foret

Affichage des 10 000 cellules avec codage couleur :
- Vert : Foret intacte
- Orange : En feu
- Rouge : Braises
- Noir : Brule

### Graphique des statistiques

Courbe en temps reel du nombre de cellules brulees (evolution en S).

---

## Resultats attendus

### Forme de propagation

Avec vent d'est ({1,0}) :
La zone brulee prend une forme d'ellipse allongee vers l'est.

### Courbe de propagation (Sigmoide)

```
Cellules brulees
    ^
10000|                    _______
     |                ___/
5000 |            ___/
     |        ___/
   0 |_______/
     +--------------------> Temps
          (cycles)
```

### Phases de l'incendie

| Phase | Cycles | Caracteristique |
|-------|--------|-----------------|
| Latence | 1-10 | Propagation lente, aleatoire |
| Exponentielle | 10-30 | Croissance rapide (multiplication par 10 par cycle) |
| Saturation | 30-50 | Ralentissement par manque de combustible |
| Terminale | 50+ | Braises residuelles |

---

## Analyses possibles

### 1. Impact de l'humidite

| Humidite moyenne | Surface brulee | Temps total |
|-----------------|---------------|-------------|
| 20% (sec) | 95-100% | 40 cycles |
| 50% (normal) | 60-80% | 60 cycles |
| 80% (humide) | Moins de 10% | - |

### 2. Effet du vent

| Force du vent | Ratio est/ouest | Duree totale |
|---------------|-----------------|--------------|
| 0.0 (aucun) | 1:1 (symetrique) | 80 cycles |
| 0.5 | 3:1 | 60 cycles |
| 1.0 | 5:1 | 45 cycles |

### 3. Role des types de vegetation

- Herbe : Propagation rapide mais courte duree
- Arbres matures : Resistent mieux mais brulent longtemps

---

## Personnalisation

### Modifier les parametres

Dans la section `global` :

```
point direction_vent <- {1.0, 1.0};    // Vent diagonal
float force_vent <- 1.0;                // Vent fort
float propagation_base <- 0.5;          // Feu plus agressif
```

### Ajouter plusieurs points d'ignition

```
reflex allumage when: cycle = 1 {
    // Premier feu
    etat <- 2;
    temperature <- 120.0;
    
    // Deuxieme feu (autre cellule)
    ask cellule at_location {50,50} {
        etat <- 2;
        temperature <- 120.0;
    }
}
```

### Activer les interventions humaines

```
reflex coupe_feu when: cycle mod 20 = 0 {
    ask cellule where (each.etat = 2) at_distance 2 {
        etat <- 4;  // Eteindre artificiellement
    }
}
```

---

## Concepts scientifiques

### Systemes complexes
- **Emergence** : Des regles locales simples creent un comportement global complexe
- **Non-linearite** : L'effet de l'humidite n'est pas proportionnel

### Points critiques (Tipping points)
- Sous 30% d'humidite moyenne -> destruction totale
- Au-dessus de 70% -> auto-extinction

### Phenomenes observes
- Effet domino : Une cellule en feu en enflamme plusieurs
- Propagation preferentielle : Dans l'axe du vent
- Memoire du systeme : Zones brulees ne se rallument plus

---

## Depannage

### Probleme : La simulation ne demarre pas
Solution : Verifiez que GAMA est en version 1.8+ et que Java est installe

### Probleme : Pas d'affichage graphique
Solution : Verifiez que l'experience est en mode `type: gui`

### Probleme : Propagation trop rapide/lente
Solution : Ajustez `propagation_base` (0.1 = lent, 0.5 = rapide)

---

## References

- GAMA Platform : https://gama-platform.org/
- Theorie des feux de foret : Rothermel (1972) - Mathematical model for fire propagation
- Systemes multi-agents : Wooldridge (2009) - An Introduction to MultiAgent Systems

---

## Auteurs

- Master Data Sciences & AI - M1
- Encadrement : Professeur Selain Kasereka & Mr Alidor Mbayandjambe

---

## Version

- Date : Decembre 2026
- Version : 1.0
- Statut : Production ready

---

## Licence

Ce projet est destine a un usage pedagogique dans le cadre du Master Data Sciences & AI.

---

## Remerciements

Merci a l'equipe pedagogique pour leur accompagnement et aux developpeurs de GAMA pour cette plateforme exceptionnelle.

---
