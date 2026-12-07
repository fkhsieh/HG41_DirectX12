#pragma once

class Light
{
private:

	XMFLOAT3	m_Position{ 0.0f, 0.0f, 0.0f };
	XMFLOAT3	m_Target{ 0.0f, 0.0f, 0.0f };
	
	float	m_Time = 0.0f;
public:

	Light();

	void Update();
	void Draw();
};

