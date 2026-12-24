"""Prepara os cães, os gatos e as pessoas em estilo facetado, a partir dos modelos originais.

Precisa do Blender como módulo do Python (pip install bpy). Rode na raiz, com uma pasta que tenha
gato.fbx, husky.glb, shiba.glb, gente/*.glb, gente/tex/* e anim/{f,m}.glb:

    python3 ferramentas/criar_personagens.py PASTA [gato|husky|shiba|gente|movimentos]

As licenças e os endereços dos originais estão em arte/pets/LICENCAS.md e arte/gente/LICENCAS.md.
As poses que os originais não têm (deitar, comer, brincar...) são criadas aqui.
"""
import glob
import math
import os
import sys

import bpy
import bmesh  # Só existe depois do bpy.
import numpy as np
from mathutils import Matrix, Vector

ORIGEM = sys.argv[1]
PARTES = sys.argv[2:] or ["gato", "husky", "shiba", "gente", "movimentos"]
QUADROS = 24  # Por segundo.

ELENCO = [
    "Female_Adult_01", "Medical_Female_01", "Gardener_Male_01", "Female_Adult_03", "Construction_Male_02",
    "Male_Adult_04", "Female_Adult_02", "Male_Adult_01", "Female_Adult_05", "Business_Male_01", "Female_Adult_08",
]


def abrir(arquivo):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if arquivo.endswith(".fbx"):
        bpy.ops.import_scene.fbx(filepath=arquivo)
    else:
        bpy.ops.import_scene.gltf(filepath=arquivo)
    bpy.context.scene.render.fps = QUADROS
    esqueleto = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    malhas = [o for o in bpy.data.objects if o.type == "MESH" and o.find_armature()]
    malha = max(malhas, key=lambda o: len(o.data.polygons)) if malhas else None
    for o in list(bpy.data.objects):
        if o.type == "MESH" and o != malha:
            bpy.data.objects.remove(o)
    return esqueleto, malha


def salvar(arquivo, animacoes=True):
    bpy.ops.export_scene.gltf(
        filepath=arquivo, export_format="GLB", export_yup=True, export_animations=animacoes,
        export_animation_mode="ACTIONS", export_force_sampling=False, export_optimize_animation_size=True,
        export_vertex_color="ACTIVE", export_image_format="NONE")
    print("salvo", arquivo, os.path.getsize(arquivo) // 1024, "KB")


def facetar(malha):
    if malha.data.has_custom_normals:
        bpy.context.view_layer.objects.active = malha
        malha.select_set(True)
        bpy.ops.mesh.customdata_custom_splitnormals_clear()
    for p in malha.data.polygons:
        p.use_smooth = False
        p.material_index = 0
    while len(malha.data.materials) > 1:
        malha.data.materials.pop(index=-1)


# --- Poses -----------------------------------------------------------------------------------


class Pose:
    """Gira cada osso em torno da própria junta, nos eixos do mundo em repouso.

    `mexer` guarda giros por osso; `levar` põe a ponta de uma perna de dois ossos em um lugar.
    """

    def __init__(self, esqueleto):
        self.e = esqueleto
        self.w = esqueleto.matrix_world.copy()
        self.repouso = {b.name: self.w @ b.matrix_local for b in esqueleto.data.bones}
        self.ordem = [b for b in esqueleto.data.bones]
        self.limpar()

    def limpar(self):
        self.giro, self.passo, self.fixo = {}, {}, {}

    def junta(self, osso):
        return self.repouso[osso].translation.copy()

    def mexer(self, osso, giro=(0, 0, 0), passo=(0, 0, 0)):
        g = Matrix.Identity(3)
        for eixo, graus in zip("XYZ", giro):
            g = Matrix.Rotation(math.radians(graus), 3, eixo) @ g
        self.giro[osso] = g.to_4x4()
        self.passo[osso] = Vector(passo)

    def _mudanca(self, osso, feitas):
        if osso.name in self.fixo:
            return self.fixo[osso.name]
        pai = feitas[osso.parent.name] if osso.parent else Matrix.Identity(4)
        if osso.name not in self.giro:
            return pai
        h = self.junta(osso.name)
        return pai @ Matrix.Translation(h + self.passo[osso.name]) @ self.giro[osso.name] @ Matrix.Translation(-h)

    def mudancas(self):
        feitas = {}
        for b in self.ordem:
            feitas[b.name] = self._mudanca(b, feitas)
        return feitas

    def levar(self, coxa, canela, ponta, alvo, lateral):
        """Dobra coxa e canela, no mesmo sentido do repouso, para a ponta chegar ao alvo."""
        a, b, p = self.junta(coxa), self.junta(canela), Vector(ponta)
        pai = self.e.data.bones[coxa].parent
        inicio = (self.mudancas()[pai.name] if pai else Matrix.Identity(4)) @ a
        l1, l2 = (b - a).length, (p - b).length
        rumo = Vector(alvo) - inicio
        d = max(abs(l1 - l2) + 0.02 * l1, min((l1 + l2) * 0.998, rumo.length))
        rumo.normalize()
        fim = inicio + rumo * d
        eixo = Vector(lateral)
        lado = 1.0 if (b - a).cross(p - a).dot(eixo) > 0 else -1.0
        cosseno = (l1 * l1 + d * d - l2 * l2) / (2 * l1 * d)
        abre = math.acos(max(-1, min(1, cosseno)))
        normal = (eixo - rumo * eixo.dot(rumo)).normalized()
        joelho = inicio + Matrix.Rotation(-abre * lado, 3, normal) @ rumo * l1

        def moldura(origem, direcao):
            z = direcao.normalized()
            x = (eixo - z * eixo.dot(z)).normalized()
            m = Matrix((x, z.cross(x), z)).transposed().to_4x4()
            return Matrix.Translation(origem) @ m
        self.fixo[coxa] = moldura(inicio, joelho - inicio) @ moldura(a, b - a).inverted()
        self.fixo[canela] = moldura(joelho, fim - joelho) @ moldura(b, p - b).inverted()
        return fim

    def gravar(self, quadro):
        feitas = self.mudancas()
        mundo = {n: self.w.inverted() @ feitas[n] @ self.repouso[n] for n in feitas}
        for b in self.ordem:
            pb = self.e.pose.bones[b.name]
            if b.parent:
                base = (b.parent.matrix_local.inverted() @ b.matrix_local).inverted() @ mundo[b.parent.name].inverted() @ mundo[b.name]
            else:
                base = b.matrix_local.inverted() @ mundo[b.name]
            pb.rotation_mode = "QUATERNION"
            antes = pb.rotation_quaternion.copy()
            lugar, giro, _ = base.decompose()
            if quadro > 0:
                giro.make_compatible(antes)
            pb.location, pb.rotation_quaternion, pb.scale = lugar, giro, (1, 1, 1)
            for campo in ("location", "rotation_quaternion", "scale"):
                pb.keyframe_insert(campo, frame=quadro)


def criar_movimento(esqueleto, nome, segundos, montar, passos=8):
    """`montar(pose, t)` arma a pose no instante t, de 0 a 1; 0 e 1 são iguais para repetir sem salto."""
    pose = Pose(esqueleto)
    esqueleto.animation_data_create()
    esqueleto.animation_data.action = bpy.data.actions.new(nome)
    for i in range(passos + 1):
        pose.limpar()
        montar(pose, i / passos)
        pose.gravar(round(i * segundos * QUADROS / passos))
    esqueleto.animation_data.action = None


def onda(t, vezes=1.0, fase=0.0):
    return math.sin((t * vezes + fase) * math.tau)


def movimentos_do_animal(e, m):
    """Poses dos cães e dos gatos. `m` diz como cada esqueleto chama as partes do corpo.

    Medidas em alturas do original (cerca de 3); `f` é o sentido da frente e `l`, o eixo lateral.
    """
    f, l = m["frente"], Vector(m["lateral"])
    sinal = m["sinal"]  # Giro positivo no eixo lateral deve baixar o focinho.

    def inclinar(graus):
        return tuple(l * graus * sinal)

    def pernas(p, frente=0.0, tras=0.0, sobe_tras=0.0, vira=0.0, abre=0.0, sobe_frente=(0, 0)):
        for i, x in enumerate(m["pernas_frente"]):
            pe = p.junta(x["pe"]) if x["pe"] else Vector(x["ponta"])
            lado = 1 if pe.dot(l) > 0 else -1
            vai = f * frente + l * lado * abre + Vector((0, 0, sobe_frente[i % 2]))
            fim = p.levar(x["coxa"], x["canela"], pe, pe + vai, l)
            p.fixo[x["pe"]] = Matrix.Translation(fim - pe)
        for x in m["pernas_tras"]:
            pe = p.junta(x["pe"])
            lado = 1 if pe.dot(l) > 0 else -1
            giro = Matrix.Translation(f * tras + l * lado * abre + Vector((0, 0, sobe_tras))) @ Matrix.Translation(pe) \
                @ Matrix.Rotation(math.radians(vira * sinal), 4, l) @ Matrix.Translation(-pe)
            alvo = giro @ Vector(x["ponta"])
            fim = p.levar(x["coxa"], x["canela"], x["ponta"], alvo, l)
            solto = Matrix.Translation(fim - alvo) @ giro
            p.fixo[x["pe"]] = solto
            if x["jarrete"]:
                p.fixo[x["jarrete"]] = solto

    def rabo(p, lado=0.0, baixar=0.0):
        for osso in m["rabo"]:
            p.mexer(osso, tuple(Vector((0, 0, lado)) + l * baixar * -sinal))

    def pescoco(p, desce, vira=0.0, tomba=0.0):
        n = len(m["pescoco"])
        for osso in m["pescoco"]:
            p.mexer(osso, tuple(l * (desce * sinal / n) + Vector((0, 0, vira / n)) + f * (tomba / n)))

    def corpo(p, desce=0.0, inclina=0.0, rola=0.0, vira=0.0):
        p.mexer(m["corpo"], tuple(l * inclina * sinal + f * rola + Vector((0, 0, vira))), (0, 0, -desce))

    def dormir(p, t):
        corpo(p, m["deitar"] - 0.03 * onda(t), m["assentar"])
        pescoco(p, m["dormir_pescoco"] - 1.5 * onda(t))
        rabo(p, m["enrolar"], m["dormir_rabo"])
        pernas(p, m["maos"], m["pes"], 0.0, m["dobrar_pe"], 0.08)

    def comer(p, t):
        corpo(p, 0.3, 8)
        pescoco(p, m["comer"] + 7 * onda(t, 2))
        rabo(p, 6 * onda(t))
        pernas(p, 0.25, 0.0)

    def feliz(p, t):
        pulo = abs(onda(t))
        corpo(p, 0.22 - 0.4 * pulo, 0, 0, 5 * onda(t))
        pescoco(p, -12, 0, 12 * onda(t))
        rabo(p, 16 * onda(t, 2))
        pernas(p, sobe_frente=(max(0, onda(t)) * 0.45, max(0, -onda(t)) * 0.45))

    def medo(p, t):
        corpo(p, 0.55 + 0.02 * onda(t, 4), -6, 2 * onda(t, 4))
        pescoco(p, 22, 0, 0)
        rabo(p, 2 * onda(t, 4), m["rabo_medo"])
        pernas(p, 0.25, 0.1)

    def sacudir(p, t):
        corpo(p, 0.12, 0, 9 * onda(t, 2))
        pescoco(p, 8, 14 * onda(t, 2, 0.1), 14 * onda(t, 2, 0.2))
        rabo(p, 12 * onda(t, 2, 0.3))
        pernas(p, abre=0.08)

    criar_movimento(e, "sleep", 3.2, dormir)
    criar_movimento(e, "eat", 1.4, comer, 16)
    criar_movimento(e, "positive", 0.9, feliz, 16)
    criar_movimento(e, "scared", 0.8, medo, 16)
    criar_movimento(e, "shake", 0.9, sacudir, 16)


def manter(nomes):
    """Fica só com as animações usadas, já com o nome que o jogo chama."""
    for acao in list(bpy.data.actions):
        novo = nomes.get(acao.name.split("|")[-1])
        if novo:
            acao.name = novo
        else:
            bpy.data.actions.remove(acao)


# --- Animais ---------------------------------------------------------------------------------


def medidas(malha, valores):
    """Guarda onde cada ponto fica no corpo em repouso: é por aí que o shader pinta a pelagem."""
    me = malha.data
    while me.uv_layers:
        me.uv_layers.remove(me.uv_layers[0])
    u1, u2 = me.uv_layers.new(name="UV1"), me.uv_layers.new(name="UV2")
    for p in me.polygons:
        for li in p.loop_indices:
            a, b, c, d = valores(p, me.vertices[me.loops[li].vertex_index])
            u1.data[li].uv = (a, 1.0 - b)
            u2.data[li].uv = (c, 1.0 - d)


def gato():
    e, malha = abrir(ORIGEM + "/gato.fbx")
    manter({"Idle": "idle", "Walking": "walk"})
    bpy.context.view_layer.objects.active = malha
    malha.select_set(True)
    # Uma divisão arredonda o corpo, que no original tem só 400 faces.
    s = malha.modifiers.new("s", "SUBSURF")
    s.levels = 1
    bpy.ops.object.modifier_move_to_index(modifier="s", index=0)
    bpy.ops.object.modifier_apply(modifier="s")
    rosa = [i for i, x in enumerate(malha.material_slots) if x.material.name.startswith("Pink")]
    ossos_rabo = {g.index for g in malha.vertex_groups if g.name in ("Bone.004", "Bone.005", "Bone.006", "Bone.007")}
    raiz_rabo = Vector((-1.75, 0, 2.3))

    def valores(p, v):
        x, y, z = malha.matrix_world @ v.co
        no_rabo = sum(g.weight for g in v.groups if g.group in ossos_rabo) > 0.5
        rabo = max(0.02, (Vector((x, y, z)) - raiz_rabo).length) if no_rabo else 0.0
        return x, z, y, 10.0 + rabo if p.material_index in rosa else rabo
    medidas(malha, valores)
    facetar(malha)
    movimentos_do_animal(e, {
        "frente": Vector((1, 0, 0)), "lateral": (0, 1, 0), "sinal": 1, "corpo": "Bone",
        "pescoco": ["Bone.002", "Bone.003"], "rabo": ["Bone.004", "Bone.005", "Bone.006", "Bone.007"],
        "pernas_frente": [{"coxa": a, "canela": b, "pe": c, "ponta": None} for a, b, c in
                          (("Bone.014", "Bone.015", "Bone.016"), ("Bone.017", "Bone.018", "Bone.019"))],
        "pernas_tras": [{"coxa": a, "canela": b, "pe": c, "jarrete": None, "ponta": d} for a, b, c, d in
                        (("Bone.008", "Bone.009", "Bone.010", (-1.99, 0.53, 0.04)), ("Bone.011", "Bone.012", "Bone.013", (-2.0, -0.53, 0.04)))],
        "deitar": 1.22, "assentar": 0, "dobrar_pe": 0, "maos": 0.75, "pes": 0.95, "dormir_pescoco": 40, "enrolar": 32, "dormir_rabo": 30,
        "comer": 62, "rabo_medo": 24,
    })
    salvar("arte/pets/gato.glb")


def cao(nome, partes):
    e, malha = abrir(ORIGEM + "/%s.glb" % nome)
    manter({"Idle-loop": "idle", "Walk-loop": "walk", "Gallop-loop": "run"})
    b = bmesh.new()
    b.from_mesh(malha.data)
    bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-5)
    b.to_mesh(malha.data)
    b.free()
    codigo = [next((c for n, c in partes if x.material.name.startswith(n)), 0) for x in malha.material_slots]

    def valores(p, v):
        x, y, z = v.co * 100.0
        return -y, z, x, float(codigo[p.material_index])
    medidas(malha, valores)
    facetar(malha)

    def lado(s):
        return {"coxa": "FrontUpperLeg." + s, "canela": "FrontLowerLeg." + s, "pe": "IKFrontLeg." + s, "ponta": None}

    def tras(s):
        r = e.matrix_world @ e.data.bones["BackLowerLeg." + s].head_local
        return {"coxa": "BackLeg." + s, "canela": "BackUpperLeg." + s, "jarrete": "BackLowerLeg." + s, "pe": "IKBackLeg." + s, "ponta": tuple(r)}
    movimentos_do_animal(e, {
        "frente": Vector((0, -1, 0)), "lateral": (1, 0, 0), "sinal": 1, "corpo": "Body",
        "pescoco": ["Neck1", "Neck2", "Neck3"], "rabo": ["Tail1", "Tail2", "Tail3"],
        "pernas_frente": [lado("L"), lado("R")], "pernas_tras": [tras("L"), tras("R")],
        "deitar": 1.12, "assentar": -4, "dobrar_pe": -58, "maos": 0.75, "pes": 0.75, "dormir_pescoco": 40, "enrolar": 14, "dormir_rabo": 20,
        "comer": 78, "rabo_medo": 26,
    })
    salvar("arte/pets/%s.glb" % nome)


# --- Pessoas ---------------------------------------------------------------------------------


def pessoa(nome):
    """Reduz a malha e troca as fotos por uma cor em cada face."""
    e, malha = abrir(ORIGEM + "/gente/%s.glb" % nome)
    for acao in list(bpy.data.actions):
        bpy.data.actions.remove(acao)
    fotos = []
    for s in malha.material_slots:
        parte = s.material.name.split("_")[1].split(".")[0]
        foto = bpy.data.images.load(glob.glob(ORIGEM + "/gente/tex/%s_%s_color.*[gG]" % (nome, parte))[0])
        w, h = foto.size
        a = np.array(foto.pixels[:]).reshape(h, w, -1)[:, :, :3]
        q = max(1, w // (14 if parte == "head" else 40))
        fotos.append(a[:h // q * q, :w // q * q].reshape(h // q, q, w // q, q, 3).mean((1, 3)))
    bpy.context.view_layer.objects.active = malha
    malha.select_set(True)
    d = malha.modifiers.new("d", "DECIMATE")
    d.ratio = min(1.0, 1700 / len(malha.data.polygons))
    bpy.ops.object.modifier_move_to_index(modifier="d", index=0)
    bpy.ops.object.modifier_apply(modifier="d")
    me = malha.data
    uv = me.uv_layers[0].data
    cores = me.color_attributes.new("Cor", "BYTE_COLOR", "CORNER")
    for p in me.polygons:
        a = fotos[p.material_index]
        h, w, _ = a.shape
        u, v = (sum(uv[li].uv[i] for li in p.loop_indices) / len(p.loop_indices) % 1 for i in (0, 1))
        c = a[int(v * (h - 1)), int(u * (w - 1))]
        c = np.round(np.clip((c - c.mean()) * 1.2 + c.mean() * 1.12, 0, 1) * 14) / 14
        for li in p.loop_indices:
            cores.data[li].color = (*c, 1)
    me.color_attributes.active_color = cores
    while me.uv_layers:
        me.uv_layers.remove(me.uv_layers[0])
    facetar(malha)
    salvar("arte/gente/%s.glb" % nome.lower(), False)


def movimentos(letra):
    """Um arquivo só com o esqueleto e as animações, que serve a todas as pessoas do mesmo tipo."""
    e, _ = abrir(ORIGEM + "/anim/%s.glb" % letra)
    manter({"idle-loop": "idle", "walk-loop": "walk", "run-loop": "sprint", "talk-loop": "emote-yes"})
    ficam = ("Pelvis", "Thigh", "Calf", "Foot", "Toe", "Spine", "Clavicle", "UpperArm", "Forearm", "Hand", "Neck", "Head")
    for acao in bpy.data.actions:
        for camada in acao.layers:
            for tira in camada.strips:
                for saco in tira.channelbags:
                    for c in list(saco.fcurves):
                        osso = c.data_path.split('"')[1]
                        if not (osso in ("Root", "Bip01") or any(osso.endswith(x) or osso.endswith(x + "0") for x in ficam)) or c.data_path.endswith("scale"):
                            saco.fcurves.remove(c)
                            continue
                        # O original tem um ponto por quadro; um a cada três basta para pessoas vistas de cima.
                        pontos = [(k.co[0], k.co[1]) for k in c.keyframe_points]
                        if len(pontos) > 12:
                            pontos = pontos[:-1:3] + [pontos[-1]]
                            c.keyframe_points.clear()
                            c.keyframe_points.add(len(pontos))
                            c.keyframe_points.foreach_set("co", [x for p in pontos for x in p])
                            for k in c.keyframe_points:
                                k.interpolation = "LINEAR"
                            c.update()

    def cuidar(p, t):
        """Agachada, com as mãos trabalhando à frente."""
        frente, lado = Vector((0, -1, 0)), Vector((1, 0, 0))
        p.mexer("Bip01", (0, 0, 0), (0, 0.12, -0.34))
        p.mexer("Bip01 Spine", (22, 0, 0))
        p.mexer("Bip01 Spine1", (16 + 2 * onda(t), 0, 0))
        p.mexer("Bip01 Neck", (-6, 0, 0))
        for s, fase in (("L", 0.0), ("R", 0.5)):
            pe = p.junta("Bip01 %s Foot" % s)
            fim = p.levar("Bip01 %s Thigh" % s, "Bip01 %s Calf" % s, pe, pe + frente * (0.16 if s == "L" else -0.12), lado)
            p.fixo["Bip01 %s Foot" % s] = Matrix.Translation(fim - pe)
            mao = p.junta("Bip01 %s Hand" % s)
            x = 0.13 if mao.x > 0 else -0.13
            alvo = Vector((x, -0.55 - 0.07 * onda(t, 2, fase), 0.62 + 0.05 * onda(t, 2, fase + 0.25)))
            p.levar("Bip01 %s UpperArm" % s, "Bip01 %s Forearm" % s, mao, alvo, lado)
    criar_movimento(e, "interact-right", 1.2, cuidar, 16)
    salvar("arte/gente/movimentos_%s.glb" % letra)


if "gato" in PARTES:
    gato()
if "husky" in PARTES:
    cao("husky", [("Material.001", 1), ("Material.006", 2), ("Material.003", 3), ("Material.002", 4)])
if "shiba" in PARTES:
    cao("shiba", [("Main_Light", 1), ("Black", 2), ("Eyes_White", 3), ("Eyes_Pupil", 5), ("Eyes_Black", 4)])
if "gente" in PARTES:
    for quem in ELENCO:
        pessoa(quem)
if "movimentos" in PARTES:
    movimentos("f")
    movimentos("m")
