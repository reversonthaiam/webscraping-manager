module Authenticable
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_user!
  end

  private

  def authenticate_user!
    token = request.headers["Authorization"]&.split(" ")&.last

    if token.nil?
      render json: { error: "Token nao informado" }, status: :unauthorized
      return
    end

    response = AuthService.validate_token(token)

    if response[:valid]
      @current_user = response[:user]
    else
      render json: { error: "Token invalido ou expirado" }, status: :unauthorized
    end
  end
end