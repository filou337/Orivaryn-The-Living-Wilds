class_name Depecage
extends Recoltable
## Dépecer une bête tuée (fiche docs/fiches/chasse.md) : se « récolte » comme un caillou (on tient Action, la
## barre se remplit : 3 s, 6 s pour l'ours), mais il faut tenir le couteau en main, et le butin vient du corps.

var corps: Corps


func _init(quel_corps: Corps = null) -> void:
	super("", 8.0)
	corps = quel_corps


## Pas de « donne » : le héros ne compose pas le message lui-même (le corps en donne plusieurs).
func gain() -> Dictionary:
	return {"duree_s": float(Reglages.donnees.get("chasse", {}).get("depecer_s", {}).get(corps.sorte, 3.0))}


func refus() -> String:
	return "" if EtatJoueur.tient("couteau") else "Il faut un couteau"


func recolter() -> bool:
	corps.depecer()
	return true
