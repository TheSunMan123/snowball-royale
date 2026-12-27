# two flat tiles that carry the icon sheet and the effect pictures, so Studio's importer uploads them. python3 sheets.py -> sheets.glb
import bpy,os
H=os.path.dirname(os.path.abspath(__file__))+'/'; bpy.ops.wm.read_factory_settings(use_empty=True)
for i,n in enumerate(('icons','fx')):
    bpy.ops.mesh.primitive_plane_add(size=1,location=(i*1.5,0,0)); o=bpy.context.object; o.name=o.data.name='sheet_'+n; m=bpy.data.materials.new(n); m.use_nodes=True; t=m.node_tree; b=t.nodes['Principled BSDF']; a=t.nodes.new('ShaderNodeTexImage'); a.image=bpy.data.images.load(H+n+'.png'); t.links.new(a.outputs[0],b.inputs['Base Color']); t.links.new(a.outputs[1],b.inputs['Alpha']); m.surface_render_method='BLENDED'; o.data.materials.append(m)
bpy.ops.export_scene.gltf(filepath=H+'sheets.glb',export_format='GLB',export_yup=True)
