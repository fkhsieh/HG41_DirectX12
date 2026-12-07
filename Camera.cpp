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
