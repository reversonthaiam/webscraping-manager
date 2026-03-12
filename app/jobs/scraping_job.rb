class ScrapingJob < ApplicationJob
  queue_as :scraping

  def perform(task_id)
    task = Task.find(task_id)
    task.update(status: "processando")

    result = ScrapingService.scrape(task.url)

    if result[:success]
      task.update(
        status: "concluida",
        brand: result[:brand],
        model: result[:model],
        price: result[:price],
        completed_at: Time.current
      )

      NotificationService.notify(
        event_type: "task_completed",
        task_id: task.id,
        user_id: task.user_id,
        user_email: task.user_email,
        payload: {
          brand: result[:brand],
          model: result[:model],
          price: result[:price]
        }
      )
    else
      task.update(
        status: "falha",
        error_message: result[:error]
      )

      NotificationService.notify(
        event_type: "task_failed",
        task_id: task.id,
        user_id: task.user_id,
        user_email: task.user_email,
        payload: { error: result[:error] }
      )
    end
  end
end