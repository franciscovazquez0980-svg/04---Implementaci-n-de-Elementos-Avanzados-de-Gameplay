extends Control

# Esta función se conecta al botón "Nueva Partida"
# Carga la escena principal del juego (tu nivel "mundo")
func _on_nueva_partida_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/mundo.tscn")


# Esta función se conecta al botón "Cargar Partida"
# Por ahora, solo imprime un mensaje.
# Más adelante, aquí irá la lógica para cargar datos guardados.
func _on_cargar_partida_pressed() -> void:
	print("Lógica de Cargar Partida... (pendiente)")
	# Ejemplo de cómo podría ser en el futuro:
	# if FileAccess.file_exists("user://savegame.dat"):
	#     get_tree().change_scene_to_file("res://scenes/mundo.tscn")
	#     # Aquí llamarías a tu función de carga
	# else:
	#     print("No se encontró archivo de guardado.")


# Esta función se conecta al botón "Opciones"
# Carga una escena separada para las opciones.
func _on_opciones_pressed() -> void:
	# Debes crear esta escena: "opciones.tscn"
	get_tree().change_scene_to_file("res://scenes/opciones.tscn")


# Esta función se conecta al botón "Salir"
# Cierra la aplicación. (Nota: Solo funciona en el juego exportado).
func _on_salir_pressed() -> void:
	get_tree().quit()
