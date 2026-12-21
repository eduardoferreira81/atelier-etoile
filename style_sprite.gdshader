shader_type canvas_item;
render_mode unshaded;
uniform float hue_shift = 0.0;
uniform float slice_min = 0.0;
uniform float slice_max = 1.0;
vec3 rgb_to_hsv(vec3 c) {
 vec4 K=vec4(0.0,-1.0/3.0,2.0/3.0,-1.0);
 vec4 p=mix(vec4(c.bg,K.wz),vec4(c.gb,K.xy),step(c.b,c.g));
 vec4 q=mix(vec4(p.xyw,c.r),vec4(c.r,p.yzx),step(p.x,c.r));
 float d=q.x-min(q.w,q.y);
 return vec3(abs(q.z+(q.w-q.y)/(6.0*d+1e-10)),d/(q.x+1e-10),q.x);
}
vec3 hsv_to_rgb(vec3 c) {
 vec3 p=abs(fract(c.xxx+vec3(0.0,2.0/3.0,1.0/3.0))*6.0-3.0);
 return c.z*mix(vec3(1.0),clamp(p-1.0,0.0,1.0),c.y);
}
void fragment() {
 vec4 c=texture(TEXTURE,UV);
 c.a*=smoothstep(0.58,0.88,c.a);
 c.a*=step(slice_min,UV.y)*(1.0-step(slice_max,UV.y));
 if(hue_shift!=0.0) {
  vec3 h=rgb_to_hsv(c.rgb); h.x=fract(h.x+hue_shift); c.rgb=hsv_to_rgb(h);
 }
 COLOR=c;
}
