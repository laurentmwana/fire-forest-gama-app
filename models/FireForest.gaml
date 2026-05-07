/**
* Nom : FireForest
* Modèle : Simulation incendie forestier
* Version : corrigée + VF
*/

model FireForest

global {
    // 🌬️ Vent global
    point direction_vent <- {1.0, 0.0};
    float force_vent <- 0.5;

    // 🔥 paramètres du feu
    float propagation_base <- 0.25;

    // 📊 statistiques
    int cellules_brulees <- 0;
    
    // Constante pi
    float pi <- 3.141592653589793;

    init {
        create cellule number: 10000;
    }

    reflex mise_a_jour_stats {
        cellules_brulees <- length(cellule where (each.etat = 4));
    }
}

/* =========================
   🌍 CELLULE DE FORÊT
========================= */

species cellule {
    float humidite <- rnd(1.0);
    float temperature <- 20.0;
    float combustible <- 1.0;

    string type_vegetation;
    int etat <- 0;

    // 0 = intact
    // 2 = en feu
    // 3 = braise
    // 4 = brûlé

    init {
        float r <- rnd(1.0);

        if (r < 0.3) {
            type_vegetation <- "herbe";
            combustible <- 1.0;
        } else if (r < 0.6) {
            type_vegetation <- "arbuste";
            combustible <- 2.0;
        } else if (r < 0.85) {
            type_vegetation <- "arbre_jeune";
            combustible <- 3.0;
        } else {
            type_vegetation <- "arbre_mature";
            combustible <- 5.0;
        }
    }

    /* 🔥 départ du feu */
    reflex allumage when: cycle = 1 {
        etat <- 2;
        temperature <- 120.0;
    }

    /* 🔥 propagation du feu */
    reflex propagation {
        if etat = 2 {
            ask cellule at_distance 1 {
                if etat = 0 {
                    float probabilite <- propagation_base;

                    // 🌿 humidité réduit le feu
                    probabilite <- probabilite * (1.0 - humidite);

                    // 🌱 type de végétation
                    if type_vegetation = "herbe" {
                        probabilite <- probabilite + 0.3;
                    }
                    if type_vegetation = "arbre_mature" {
                        probabilite <- probabilite - 0.1;
                    }

                    // 🌬️ effet du vent
                    point vecteur <- {location.x - myself.location.x, location.y - myself.location.y};
                    float angle <- atan2(vecteur.y, vecteur.x) * 180.0 / 3.141592653589793;
                    float angle_vent <- atan2(direction_vent.y, direction_vent.x) * 180.0 / 3.141592653589793;
                    float diff_angle <- abs(angle - angle_vent);
                    if diff_angle < 45.0 {
                        probabilite <- probabilite + force_vent;
                    }

                    // 🔥 ignition
                    if rnd(1.0) < probabilite {
                        etat <- 2;
                        temperature <- 120.0;
                    }
                }
            }
        }
    }

    /* 🔥 évolution du feu */
    reflex evolution_feu {
        if etat = 2 {
            temperature <- temperature - 10.0;
            combustible <- combustible - 0.3;

            if temperature <= 40.0 or combustible <= 0.0 {
                etat <- 3; // braise
            }
        }
    }

    /* 🌑 extinction */
    reflex extinction {
        if etat = 3 {
            etat <- 4;
        }
    }

    /* 🌫️ humidité */
    reflex humidite_evolution {
        if etat = 2 {
            humidite <- humidite - 0.02;
        } else {
            humidite <- humidite + 0.005;
        }
        humidite <- max(0.0, min(1.0, humidite));
    }
}

/* =========================
   🎮 EXPÉRIMENTATION (INTERFACE)
========================= */

experiment FireForest type: gui {
    output {
        display carte {
            species cellule {
                if etat = 0 {
                    draw circle(0.5) color: rgb(34,139,34);
                } else if etat = 2 {
                    draw circle(0.5) color: rgb(255,69,0);
                } else if etat = 3 {
                    draw circle(0.5) color: rgb(139,0,0);
                } else if etat = 4 {
                    draw circle(0.5) color: rgb(47,79,79);
                }
            }
        }

        display statistiques {
            chart "Cellules brûlées" type: series {
                data "brûlé" value: cellules_brulees;
            }
        }
    }
}