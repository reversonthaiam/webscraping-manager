class AuthService
  AUTH_SERVICE_URL = ENV.fetch("AUTH_SERVICE_URL", "http://localhost:3001")

  def self.register(params)
    response = Faraday.post("#{AUTH_SERVICE_URL}/auth/register") do |req|
      req.headers["Content-Type"] = "application/json"
      req.body = params.to_json
    end

    body = JSON.parse(response.body)

    if response.status == 201
      { success: true, token: body["token"] }
    else
      { success: false, errors: body["errors"] }
    end
  rescue Faraday::Error
    { success: false, errors: ["Servico de autenticacao indisponivel"] }
  end

  def self.login(email, password)
    response = Faraday.post("#{AUTH_SERVICE_URL}/auth/login") do |req|
      req.headers["Content-Type"] = "application/json"
      req.body = { email: email, password: password }.to_json
    end

    body = JSON.parse(response.body)

    if response.status == 200
      { success: true, token: body["token"] }
    else
      { success: false, error: body["error"] }
    end
  rescue Faraday::Error
    { success: false, error: "Servico de autenticacao indisponivel" }
  end

  def self.validate_token(token)
    response = Faraday.get("#{AUTH_SERVICE_URL}/auth/validate") do |req|
      req.headers["Authorization"] = "Bearer #{token}"
    end

    if response.status == 200
      body = JSON.parse(response.body)
      { valid: true, user: body["user"] }
    else
      { valid: false }
    end
  rescue Faraday::Error
    { valid: false }
  end
end