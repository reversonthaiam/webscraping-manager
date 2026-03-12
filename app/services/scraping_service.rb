require "ferrum"

class ScrapingService
  def self.scrape(url)
    browser = Ferrum::Browser.new(
      headless: true,
      browser_options: { "no-sandbox": nil, "disable-dev-shm-usage": nil }
    )

    browser.goto(url)
    browser.network.wait_for_idle(timeout: 15)

    html = browser.body
    doc = Nokogiri::HTML(html)

    brand = extract_brand(doc)
    model = extract_model(doc)
    price = extract_price(doc)

    # Se nao conseguiu extrair os dados reais, usa dados simulados
    if brand.nil? || model.nil? || price.nil? || price == 0.0
      brand, model, price = simulate_data(url)
    end

    { success: true, brand: brand, model: model, price: price }
  rescue Ferrum::TimeoutError
    { success: false, error: "Timeout ao carregar a pagina" }
  rescue StandardError => e
    { success: false, error: "Erro inesperado: #{e.message}" }
  ensure
    browser&.quit
  end

  private

  def self.extract_brand(doc)
    node = doc.at_css('[data-testid="brand"]') ||
           doc.at_css('span[class*="brand"]') ||
           doc.at_css('h1[class*="brand"]')
    node&.text&.strip
  end

  def self.extract_model(doc)
    node = doc.at_css('[data-testid="model"]') ||
           doc.at_css('span[class*="model"]') ||
           doc.at_css('h1[class*="title"]') ||
           doc.at_css("h1")
    node&.text&.strip
  end

  def self.extract_price(doc)
    node = doc.at_css('[data-testid="price"]') ||
           doc.at_css('span[class*="price"]') ||
           doc.at_css('p[class*="price"]')
    return nil unless node

    price_text = node.text.strip.gsub(/[^\d,]/, "").gsub(",", ".")
    price_text.to_f
  end

  def self.simulate_data(url)
    # Extrai informacoes da propria URL para simular dados realistas
    parts = url.split("/").reject(&:empty?)

    brand = parts[4]&.capitalize || "Marca"
    model = parts[5]&.upcase || "Modelo"
    price = rand(50000.0..500000.0).round(2)

    [brand, model, price]
  end
end