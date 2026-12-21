shader_type canvas_item;
render_mode unshaded;
uniform vec4 lip_color : source_color = vec4(0.7,0.2,0.32,1.0);
uniform vec4 eye_color : source_color = vec4(0.58,0.3,0.47,1.0);
uniform float strength = 0.65;
float spot(vec2 p,vec2 center,vec2 radius) {
 float d=length((p-center)/radius);
 return 1.0-smoothstep(0.55,1.0,d);
}
void fragment() {
 vec4 c=texture(TEXTURE,UV);
 float lip=spot(UV,vec2(0.541,0.111),vec2(0.013,0.005));
 float eye=max(spot(UV,vec2(0.506,0.085),vec2(0.019,0.006)),spot(UV,vec2(0.563,0.078),vec2(0.018,0.006)));
 c.rgb=mix(c.rgb,eye_color.rgb,eye*strength*0.65);
 c.rgb=mix(c.rgb,lip_color.rgb,lip*strength);
 COLOR=c;
}
