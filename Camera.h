#pragma once

class Camera
{
private:

	XMFLOAT3	m_Position{ 0.0f, 0.0f, 0.0f };
	XMFLOAT3	m_Target{ 0.0f, 0.0f, 0.0f };
	float		m_Exposure = 30.0f;
	float       m_FovDegrees = 60.0f;
	float       m_NearClip = 0.1f;
	float       m_FarClip = 5000.0f;
	float       m_MoveStep = 1.0f;

public:

	Camera();

	void Update();
	void Draw();
};

