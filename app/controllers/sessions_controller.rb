class SessionsController < ApplicationController
  def register
    response = AuthService.register(user_params)

    if response[:success]
      render json: { message: "Usuario criado com sucesso", token: response[:token] }, status: :created
    else
      render json: { errors: response[:errors] }, status: :unprocessable_entity
    end
  end

  def login
    response = AuthService.login(params[:email], params[:password])

    if response[:success]
      render json: { message: "Login realizado com sucesso", token: response[:token] }, status: :ok
    else
      render json: { error: response[:error] }, status: :unauthorized
    end
  end

  private

  def user_params
    params.permit(:email, :password, :password_confirmation)
  end
end