#version 330 core

in vec4 iNormal;
in vec4 iFragPos;
in vec2 iTexCoord;

out vec4 pixelColor;

uniform sampler2D tex;
uniform int isLamp; 

#define MAX_LIGHTS 4
uniform vec4 lightPositions[MAX_LIGHTS]; 

void main(void) {
    vec4 texColor = texture(tex, iTexCoord);
    
    // 1. LAMPA: Odrobinę zmniejszamy jej własną jasność, żeby zachowała teksturę
    if (isLamp == 1) {
        pixelColor = vec4(texColor.rgb * 1.2, texColor.a); 
        return;
    }

    // 2. ŚCIANY/SUFIT: 
    vec3 n = normalize(iNormal.xyz);
    
    // Podnosimy jasność otoczenia (z 0.1 na 0.25), żeby w rogach nie było smoliście czarno
    vec3 ambient = vec3(0.25); 
    vec3 diffuseTotal = vec3(0.0);
    
    for(int i = 0; i < MAX_LIGHTS; i++) {
        vec3 lightVec = lightPositions[i].xyz - iFragPos.xyz;
        float distance = length(lightVec); 
        vec3 lightDir = normalize(lightVec);
        
        float diff = clamp(dot(n, lightDir), 0.0, 1.0);
        
        // Lekko zwiększone tłumienie - światło będzie szybciej gasnąć
        float attenuation = 1.0 / (1.0 + 0.14 * distance + 0.07 * (distance * distance));
        
        // KLUCZOWA ZMIANA: Zamiast mnożyć przez 2.0 (co przepalało sufit), mnożymy przez 0.7.
        // Dzięki temu sufit pod lampą będzie szary/lekko oświetlony, a sama lampa wybiję się na biało!
        diffuseTotal += vec3(1.0) * diff * attenuation * 0.7; 
    }
    
    vec3 finalColor = (ambient + diffuseTotal) * texColor.rgb;
    pixelColor = vec4(finalColor, texColor.a);
}