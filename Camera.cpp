#include "Main.h"
#include "RenderManager.h"
#include "Camera.h"


Camera::Camera()
{
	m_Position = { -2.0f, 500.5f, 2000.0f };
	m_Target = { 0.0f, 0.8f, 0.0f };
}

void Camera::Update()
{

}

void Camera::Draw()
{
	RenderManager* renderManager = RenderManager::GetInstance();
	
	//ImGUI
	{
		ImGui::Begin("Camera");
		ImGui::DragFloat3("Position",(float*)&m_Position, 1.0f);
		ImGui::SliderFloat("Exposure", &m_Exposure, 0.1f, 100.0f);
		

        SCENE_SETTINGS& settings =
            renderManager->GetSceneSettings();

        ImGui::SetNextWindowSize(
            ImVec2(380, 460),
            ImGuiCond_FirstUseEver);

        if (ImGui::Begin("Terrain & Water"))
        {
            //================================
            // 地形設定
            //================================
            if (ImGui::CollapsingHeader(
                "Terrain",
                ImGuiTreeNodeFlags_DefaultOpen))
            {
                ImGui::SliderFloat(
                    "Terrain Height",
                    &settings.TerrainHeight,
                    0.0f, 2000.0f);

                ImGui::SliderFloat(
                    "Terrain Frequency",
                    &settings.TerrainFrequency,
                    0.0001f, 0.01f, "%.4f");

                ImGui::SliderInt(
                    "Terrain Octaves",
                    &settings.TerrainOctaves,
                    1, 8);
            }

            //================================
            // 水面設定
            //================================
            if (ImGui::CollapsingHeader(
                "Water",
                ImGuiTreeNodeFlags_DefaultOpen))
            {
                ImGui::SliderFloat(
                    "Wave Height",
                    &settings.WaveHeight,
                    0.0f, 50.0f);

                ImGui::SliderFloat(
                    "Water Frequency",
                    &settings.WaterFrequency,
                    0.0005f, 0.015f, "%.4f");

                ImGui::SliderFloat(
                    "Water Level",
                    &settings.WaterLevel,
                    -200.0f, 500.0f);

                ImGui::SliderFloat(
                    "Wave Speed",
                    &settings.WaveSpeed,
                    0.0f, 3.0f);

                ImGui::SliderInt(
                    "Water Octaves",
                    &settings.WaterOctaves,
                    1, 8);

                ImGui::SliderFloat(
                    "Water Roughness",
                    &settings.WaterRoughness,
                    0.1f, 1.0f);

                ImGui::SliderFloat(
                    "Normal Strength",
                    &settings.NormalStrength,
                    0.0f, 1.0f);
            }
        }

        ImGui::End();
		ImGui::End();
	}
	
	//マトリクス設定
	{
		XMMATRIX view;
		XMFLOAT3 up{ 0.0f, 1.0f, 0.0f };
		view = XMMatrixLookAtLH(XMLoadFloat3(&m_Position),
								XMLoadFloat3(&m_Target),
								XMLoadFloat3(&up));

		XMMATRIX projection;
		float aspect = (float)renderManager->GetBackBufferWidth()
							/ renderManager->GetBackBufferHeight();
		projection = XMMatrixPerspectiveFovLH(1.0f, aspect, 0.1f, 5000.0f);


		CAMERA_CONSTANT constant{};
		XMStoreFloat4x4(&constant.View, XMMatrixTranspose(view));
		XMStoreFloat4x4(&constant.Projection, XMMatrixTranspose(projection));

		//カメラ位置
		constant.Position = {m_Position.x, m_Position.y,
							m_Position.z, 1.0f};

		//露出
		constant.Exposure = m_Exposure;

		renderManager->SetConstant(RenderManager::CONSTANT_TYPE::CAMERA, &constant, sizeof(constant));
	}
}
