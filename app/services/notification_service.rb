class NotificationService
  NOTIFICATION_SERVICE_URL = ENV.fetch("NOTIFICATION_SERVICE_URL", "http://localhost:3002")

  def self.notify(event_type:, task_id:, user_id:, user_email:, payload: {})
    Faraday.post("#{NOTIFICATION_SERVICE_URL}/notifications") do |req|
      req.headers["Content-Type"] = "application/json"
      req.body = {
        event_type: event_type,
        task_id: task_id,
        user_id: user_id,
        user_email: user_email,
        payload: payload
      }.to_json
    end
  rescue Faraday::Error
    Rails.logger.error("Notification service indisponivel")
  end
end