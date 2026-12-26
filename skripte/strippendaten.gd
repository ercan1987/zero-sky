class_name Strippendaten extends Resource
## Alles, was das 3D-Modell der Spielfigur braucht: Netze, Haare, Gesichtsregler, Bewegungen. Erzeugt von werkzeuge/strippe3d_import.gd
@export var netze := {}        # Teil -> ArrayMesh
@export var haare := {}        # Frisur -> {n, k, p: Image, a: Image, e: Image}
@export var regler := {}       # Name+/- -> {i, d, n}
@export var bewegung := {}     # Waffe -> {m: Image, mund: Vector3, farbe: Color}
@export var kopf := Vector3.ZERO
@export var boden := 0.0
@export var knochen := 0
@export var kopfknochen := 0
@export var namen := PackedStringArray()
@export var eltern := PackedInt32Array()
@export var gelenke := PackedVector3Array()
@export var haarnetz: ArrayMesh
