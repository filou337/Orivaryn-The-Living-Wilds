class_name MitisFantome
extends Node2D
## Outil de test (F8) : une « Mitis fantôme », invisible, immobile, qui n'attaque pas.
## Elle sert seulement à régler l'instinct tant que la vraie Mitis n'est pas codée. Fiche : docs/fiches/instinct.md
## Toute Mitis (vraie ou fantôme) est dans le groupe "mitis" et a ces deux informations :

var repere := false     # vrai : elle sait où est le héros (l'instinct monte plus vite)
var en_signal := false  # vrai : elle va bondir (l'instinct monte d'un coup au maximum)


func _ready() -> void:
	add_to_group("mitis")
