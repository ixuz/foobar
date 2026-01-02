Shader "Custom/GridShader"
{
	Properties
	{
		_EdgeColor ("Edge Color", Color) = (1,1,1,1)
        _MainColor ("Main Color", Color) = (0,0,0,1)
        _GridSize ("Grid Size", Float) = 1.0
        _GridOffsetX ("Grid Offset X", Range(0, 1)) = 0
        _GridOffsetZ ("Grid Offset Z", Range(0, 1)) = 0
        _LineThickness("Line Thickness", Range(0, 0.5)) = 0.02
        _FadeDistance ("Fade Distance", Float) = 50.0
	}
	SubShader
	{
		Tags
		{
			"RenderType"="Transparent"
			"Queue"="Transparent"
		}
		Pass
		{
			Name "Pass"
            Tags { "RenderType"="Transparent" "Queue"="Transparent" }
            
            Blend SrcAlpha OneMinusSrcAlpha
            ZWrite Off

			HLSLPROGRAM

			#pragma target 4.5
			#pragma multi_compile_instancing
			#pragma multi_compile _ DOTS_INSTANCING_ON
			#pragma vertex vert
			#pragma fragment frag

			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/SurfaceInput.hlsl"

            #ifdef DOTS_INSTANCING_ON
                #define UNITY_DOTS_INSTANCING_START(name)
                #define UNITY_DOTS_INSTANCING_END(name)
                #define UNITY_DOTS_INSTANCED_PROP(type, name) type name;
                #define UNITY_ACCESS_DOTS_INSTANCED_PROP(name, prop) prop
            #else
                #define UNITY_DOTS_INSTANCING_START(name)
                #define UNITY_DOTS_INSTANCING_END(name)
                #define UNITY_DOTS_INSTANCED_PROP(type, name) type name;
                #define UNITY_ACCESS_DOTS_INSTANCED_PROP(name, prop) prop
            #endif

            struct Attributes
            {
                float4 positionOS : POSITION;
            };

            struct Varyings
            {
                float4 positionHCS : SV_POSITION;
                float3 worldPos    : TEXCOORD0;
            };

            CBUFFER_START(UnityPerMaterial)
                UNITY_DOTS_INSTANCED_PROP(float4, _EdgeColor)
                UNITY_DOTS_INSTANCED_PROP(float4, _MainColor)
                UNITY_DOTS_INSTANCED_PROP(float , _GridSize)
                UNITY_DOTS_INSTANCED_PROP(float , _GridOffsetX)
                UNITY_DOTS_INSTANCED_PROP(float , _GridOffsetZ)
                UNITY_DOTS_INSTANCED_PROP(float , _LineThickness)
                UNITY_DOTS_INSTANCED_PROP(float , _FadeDistance)
            CBUFFER_END

            Varyings vert(Attributes IN)
            {
                Varyings OUT;
                float3 worldPos = TransformObjectToWorld(IN.positionOS.xyz);
                OUT.positionHCS = TransformWorldToHClip(worldPos);
                OUT.worldPos = worldPos;
                return OUT;
            }

            float lineFunc(float coord, float thickness)
            {
                float d = abs(frac(coord) - 0.5);
                float f = fwidth(coord);
                return 1.0 - smoothstep(thickness, thickness + f, d);
            }

			half4 frag(Varyings IN) : SV_Target
            {
                float4 edgeColor    = UNITY_ACCESS_DOTS_INSTANCED_PROP(MaterialProperties, _EdgeColor);
                float4 mainColor    = UNITY_ACCESS_DOTS_INSTANCED_PROP(MaterialProperties, _MainColor);
                float  gridSize     = UNITY_ACCESS_DOTS_INSTANCED_PROP(MaterialProperties, _GridSize);
                float  gridOffsetX  = UNITY_ACCESS_DOTS_INSTANCED_PROP(MaterialProperties, _GridOffsetX);
                float  gridOffsetZ  = UNITY_ACCESS_DOTS_INSTANCED_PROP(MaterialProperties, _GridOffsetZ);
                float  thickness    = UNITY_ACCESS_DOTS_INSTANCED_PROP(MaterialProperties, _LineThickness);
                float  fadeDist     = UNITY_ACCESS_DOTS_INSTANCED_PROP(MaterialProperties, _FadeDistance);

                float2 gridCoord = (IN.worldPos.xz + float2(gridOffsetX, gridOffsetZ)) / gridSize;
                float  lineX = lineFunc(gridCoord.x, thickness);
                float  lineZ = lineFunc(gridCoord.y, thickness);
                float  grid  = max(lineX, lineZ);

                float3 camPos = GetCameraPositionWS();
                float3 camFwd = GetWorldSpaceViewDir(float3(0,0,0)); // camera forward

                // Project ray to grid plane (y = 0)
                float t = -camPos.y / camFwd.y;
                float3 focusPoint = camPos + camFwd * t;

                // Distance from current world pixel to the focus point
                float dist = distance(IN.worldPos.xz, focusPoint.xz);
                //float fade = saturate(1.0 - dist / fadeDist);
                float fade = (fadeDist > 0) ? saturate(1.0 - dist / fadeDist) : 1.0;

                float3 finalColor = lerp(mainColor.rgb, edgeColor.rgb, grid);
                float finalAlpha = fade * mainColor.a;

                return half4(finalColor, finalAlpha);
            }

            ENDHLSL
		}
	}
}
