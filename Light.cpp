#include "Main.h"
#include "RenderManager.h"
#include "Light.h"


Light::Light()
{
	m_Position = { 3.0f, 5.0f, -2.0f };
	m_Target = { 0.0f, 0.0f, 0.0f };
}

void Light::Update()
{
	if (!RenderManager::GetInstance()->GetSceneSettings().PauseWater)
        m_Time += 1.0f / 60.0f;
}

void Light::Draw()
{
	RenderManager* renderManager = RenderManager::GetInstance();

	//ImGUI
	{
		ImGui::Begin("Light");
		ImGui::DragFloat3("Position", (float*)&m_Position, 0.1f);
		ImGui::End();
	}



	//マトリクス設定
	XMMATRIX view;
	XMMATRIX projection;
	{
		XMFLOAT3 up{ 0.0f, 1.0f, 0.0f };
		view = XMMatrixLookAtLH(XMLoadFloat3(&m_Position),
			XMLoadFloat3(&m_Target),
			XMLoadFloat3(&up));

		//float aspect = (float)renderManager->GetBackBufferWidth()
		//	/ renderManager->GetBackBufferHeight();
		//projection = XMMatrixPerspectiveFovLH(1.0f, aspect, 0.1f, 100.0f);

		projection = XMMatrixOrthographicLH(5.0f, 5.0f, 0.0f, 20.0f);


		CAMERA_CONSTANT constant{};
		XMStoreFloat4x4(&constant.View, XMMatrixTranspose(view));
		XMStoreFloat4x4(&constant.Projection, XMMatrixTranspose(projection));

		//カメラ位置
		constant.Position = { m_Position.x, m_Position.y,
							m_Position.z, 1.0f };

		renderManager->SetConstant(RenderManager::CONSTANT_TYPE::CAMERA, &constant, sizeof(constant));
	}


	//ライト設定
	{
		ENV_CONSTANT constant{};

		constant.LightDirection.x = m_Position.x - m_Target.x;
		constant.LightDirection.y = m_Position.y - m_Target.y;
		constant.LightDirection.z = m_Position.z - m_Target.z;
		constant.LightDirection.w = 0.0f;

		constant.LightColor = { 1.0f, 1.0f, 1.0f, 1.0f };

		XMStoreFloat4x4(&constant.LightView, XMMatrixTranspose(view));
		XMStoreFloat4x4(&constant.LightProjection, XMMatrixTranspose(projection));

		const SCENE_SETTINGS& settings = renderManager->GetSceneSettings();
        constant.Time = m_Time;
        constant.TerrainFrequency = settings.TerrainFrequency;
        constant.TerrainAmplitude = settings.TerrainAmplitude;
        constant.TerrainBaseHeight = settings.TerrainBaseHeight;
        constant.TerrainOctaves = settings.TerrainOctaves;
        constant.TerrainColor = settings.TerrainColor;
        constant.WaterFrequency = settings.WaterFrequency;
        constant.WaterAmplitude = settings.WaterAmplitude;
        constant.WaterLevel = settings.WaterLevel;
        constant.WaterSpeedX = settings.WaterSpeedX;
        constant.WaterSpeedZ = settings.WaterSpeedZ;
        constant.WaterOctaves = settings.WaterOctaves;
        constant.WaterColor = settings.WaterColor;

		RenderManager::GetInstance()->SetConstant(
			RenderManager::CONSTANT_TYPE::ENV, &constant, sizeof(constant));
	}


}
