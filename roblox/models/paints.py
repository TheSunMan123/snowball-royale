# seven little tiles, each wearing one player colour's picture, so one model import uploads them all. python3 paints.py -> paints.glb
import bpy,os
H=os.path.dirname(os.path.abspath(__file__))+'/'; bpy.ops.wm.read_factory_settings(use_empty=True)
for i in range(1,8):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(i*1.5,0,0)); o=bpy.context.object; o.name=o.data.name=f'paint_{i}'; o.scale=(1,.1+.02*i,1); bpy.ops.object.transform_apply(scale=True)
    m=bpy.data.materials.new(f'P{i}'); m.use_nodes=True; nt=m.node_tree; t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(H+f'paint_{i}.png'); nt.links.new(t.outputs[0],nt.nodes['Principled BSDF'].inputs['Base Color']); o.data.materials.append(m)
bpy.ops.export_scene.gltf(filepath=H+'paints.glb',export_format='GLB',export_yup=True,export_animations=False); print('ok',os.path.getsize(H+'paints.glb'))
