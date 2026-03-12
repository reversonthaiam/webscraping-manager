class TasksController < ApplicationController
  include Authenticable

  def index
    tasks = Task.where(user_id: @current_user["id"]).order(created_at: :desc)
    render json: tasks, status: :ok
  end

  def show
    task = Task.find_by(id: params[:id], user_id: @current_user["id"])

    if task
      render json: task, status: :ok
    else
      render json: { error: "Tarefa nao encontrada" }, status: :not_found
    end
  end

  def create
    task = Task.new(task_params)
    task.user_id = @current_user["id"]
    task.user_email = @current_user["email"]

    if task.save
      NotificationService.notify(
        event_type: "task_created",
        task_id: task.id,
        user_id: @current_user["id"],
        user_email: @current_user["email"],
        payload: { title: task.title }
      )

      ScrapingJob.perform_later(task.id)

      render json: { message: "Tarefa criada com sucesso", task: task }, status: :created
    else
      render json: { errors: task.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    task = Task.find_by(id: params[:id], user_id: @current_user["id"])

    if task
      task.destroy
      render json: { message: "Tarefa removida com sucesso" }, status: :ok
    else
      render json: { error: "Tarefa nao encontrada" }, status: :not_found
    end
  end

  private

  def task_params
    params.permit(:title, :url)
  end
end