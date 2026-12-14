extends CharacterBody3D

@onready var head = $head

@onready var colisao = $CollisionShape3D

var velocidade = 6.0
var velocidade_agachado = 3.0
var aceleracao = 12.0
var desacelerar = 18.0
var forca_pulo = 6.0
var gravidade = 12.0




var sensibilidade = 0.003

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	if event is InputEventMouseButton and event.pressed and Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * sensibilidade)
		head.rotate_x(-event.relative.y * sensibilidade)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-85), deg_to_rad(85))


func _physics_process(delta):
	# pulo
	if not is_on_floor():
		velocity.y -= gravidade * delta
	elif Input.is_action_just_pressed("pular"):
		velocity.y = forca_pulo

	# agachar
	var vel_atual = velocidade
	if Input.is_action_pressed("agachar"):
		vel_atual = velocidade_agachado
		head.position.y = lerp(head.position.y, 0.9, 10.0 * delta)
		colisao.shape.height = lerp(colisao.shape.height, 1.0, 10.0 * delta)
		colisao.position.y = lerp(colisao.position.y, 0.5, 10.0 * delta)
	else:
		head.position.y = lerp(head.position.y, 1.6, 10.0 * delta)
		colisao.shape.height = lerp(colisao.shape.height, 2.0, 10.0 * delta)
		colisao.position.y = lerp(colisao.position.y, 1.0, 10.0 * delta)

	# direcao
	var input_dir = Input.get_vector("esquerda", "direita", "frente", "tras")
	var direcao = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	# movimento
	if direcao:
		velocity.x = lerp(velocity.x, direcao.x * vel_atual, aceleracao * delta)
		velocity.z = lerp(velocity.z, direcao.z * vel_atual, aceleracao * delta)
	else:
		velocity.x = lerp(velocity.x, 0.0, desacelerar * delta)
		velocity.z = lerp(velocity.z, 0.0, desacelerar * delta)

	move_and_slide()
