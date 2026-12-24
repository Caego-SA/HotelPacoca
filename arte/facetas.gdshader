shader_type spatial;
// Pinta cada ponto com a cor da malha e deixa toda face plana, com arestas marcadas.

void fragment() {
	ALBEDO = pow(COLOR.rgb, vec3(1.25));
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
	vec3 face = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	NORMAL = face * sign(dot(face, VIEW));
}
