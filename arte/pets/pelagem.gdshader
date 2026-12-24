shader_type spatial;
// Pelagem desenhada pela posicao em repouso, entao acompanha o corpo sem precisar de textura.
uniform bool gato = false;
uniform bool dormindo = false;
uniform int padrao = 0; // 0 lisa, 1 rajada, 2 manto escuro, 3 pintas, 4 siames, 5 manchas, 6 mascara original
uniform vec3 base : source_color = vec3(0.8,0.6,0.35);
uniform vec3 claro : source_color = vec3(0.95,0.88,0.75);
uniform vec3 escuro : source_color = vec3(0.15,0.1,0.08);
uniform vec3 iris : source_color = vec3(0.75,0.6,0.15);
uniform float olho = 0.1; // Raio do olho do gato.
float a1(vec3 p){ p=fract(p*0.1031); p+=dot(p,p.zyx+31.32); return fract((p.x+p.y)*p.z); }
float r3(vec3 p){ vec3 i=floor(p),f=fract(p); f=f*f*(3.0-2.0*f);
 return mix(mix(mix(a1(i),a1(i+vec3(1,0,0)),f.x),mix(a1(i+vec3(0,1,0)),a1(i+vec3(1,1,0)),f.x),f.y),
 mix(mix(a1(i+vec3(0,0,1)),a1(i+vec3(1,0,1)),f.x),mix(a1(i+vec3(0,1,1)),a1(i+vec3(1,1,1)),f.x),f.y),f.z); }
void fragment(){
	float frente, alto, lado; int parte=0; float rabo=0.0;
	if(gato){ frente=UV.x; alto=UV.y; lado=UV2.x; rabo=UV2.y; if(rabo>9.0){ rabo-=10.0; parte=6; } }
	else { alto=UV.x; frente=-UV.y; lado=UV2.x; parte=int(UV2.y+0.5); }
	vec3 p=vec3(frente,alto,lado)+20.0;
	float n=r3(p*1.6), n2=r3(p*4.0);
	float barriga = gato ? smoothstep(1.55,1.15,alto-0.25*n2)*step(rabo,0.01) : smoothstep(1.35,1.05,alto-0.25*n2)*step(frente,1.5);
	float patas = smoothstep(0.55,0.35,alto-0.2*n2);
	vec3 c=base; float claros=0.0;
	if(!gato && parte==1) claros=1.0;
	if(padrao==0){ c=mix(base,claro,max(barriga*0.6,claros*0.75)); }
	else if(padrao==1){
		float o=(frente+0.35*alto+0.55*(n-0.5))/0.36;
		if(rabo>0.01) o=rabo/0.33; else if(alto<1.3) o=(alto+0.1*n)/0.25; else if(frente>2.15) o=(abs(lado)+0.25*alto)/0.17;
		float faixa=smoothstep(0.35,0.75,0.5+0.5*cos(o*6.283))*mix(0.55,1.0,n2);
		c=mix(base,escuro,faixa*0.75);
		c=mix(c,claro,max(barriga*0.7,smoothstep(2.75,2.55,alto)*smoothstep(2.65,2.85,frente)));
	} else if(padrao==2){
		float cab=smoothstep(1.35,1.6,frente);
		float manto=smoothstep(1.45,1.62,alto+0.25*(n-0.5))*(1.0-cab)*(1.0-smoothstep(1.0,1.35,frente));
		c=mix(claro,escuro,manto);
		c=mix(c,base,max(cab*smoothstep(0.08,0.16,abs(lado))*smoothstep(2.32,2.5,alto),smoothstep(1.2,1.45,alto)*(1.0-manto)*(1.0-cab)*0.9));
		if(frente<-1.3) c=mix(escuro,claro,smoothstep(2.35,2.5,alto));
	} else if(padrao==3){
		float m=1.0; vec3 g=p*2.6; vec3 i=floor(g);
		for(int x=-1;x<=1;x++) for(int y=-1;y<=1;y++) for(int z=-1;z<=1;z++){ vec3 k=i+vec3(float(x),float(y),float(z)); vec3 q=k+vec3(a1(k),a1(k+7.0),a1(k+13.0)); m=min(m,length(g-q)-0.16*a1(k+3.0)); }
		c=mix(escuro,base,smoothstep(0.22,0.30,m));
		if(alto>2.72 && abs(lado)>0.24) c=escuro;
	} else if(padrao==4){
		float ponta=max(max(patas,smoothstep(0.02,0.4,rabo)),smoothstep(2.35,2.75,frente));
		ponta=max(ponta,smoothstep(3.15,3.3,alto)*step(1.6,frente));
		c=mix(base,escuro,ponta*0.92); c=mix(c,claro,barriga*0.5*(1.0-ponta));
	} else if(padrao==5){
		float t=r3(p*vec3(1.1,1.1,0.9)+4.0);
		c=mix(claro,base,smoothstep(0.52,0.56,t)); c=mix(c,escuro,smoothstep(0.55,0.59,r3(p*1.2+11.0)));
		c=mix(c,claro,max(barriga,patas)); 
	} else { c=mix(base,claro,claros); }
	float aspero=0.95, esp=0.15;
	if(gato){
		if(parte==6) c=mix(c,vec3(0.72,0.42,0.40),0.7);
		vec2 o=vec2(abs(lado)-0.2,alto-2.9);
		float d=length(o);
		if(frente>2.35 && rabo<0.01 && dormindo){ if(d<olho*1.2 && abs(o.y+0.02-o.x*o.x*4.0)<0.022) c=vec3(0.03); }
		else if(frente>2.35 && rabo<0.01 && d<olho*1.25){
			c=mix(c,vec3(0.02),1.0);
			if(d<olho){ c=iris*(0.6+0.8*(1.0-d/olho)); if(abs(o.x)<olho*0.38) c=vec3(0.01); if(length(o-vec2(-0.03,0.045))<olho*0.24) c=vec3(0.95); }
			aspero=0.2; esp=0.5;
		}
	} else {
		if(dormindo && parte>2){ parte=0; if(alto<2.66) c=vec3(0.02); }
		if(parte==2){ c=vec3(0.02,0.018,0.018); aspero=0.35; esp=0.5; }
		if(parte==3){ c=iris*0.5; aspero=0.15; esp=0.6; }
		if(parte==4||parte==5){ c=vec3(0.008); aspero=0.1; esp=0.7; }
	}
	ALBEDO=c; ROUGHNESS=aspero; SPECULAR=esp;
}
