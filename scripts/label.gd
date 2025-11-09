extends Label

func _process(_delta):
	# Accede a la variable global de GameManager
	# str() convierte el número (int) en texto (String)
	text = "Monedas: " + str(GameManager.monedas)
