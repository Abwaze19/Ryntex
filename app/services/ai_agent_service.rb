class AiAgentService
  # Thin wrapper around the OpenAI client for task-related prompts.
  # In development without an API key, methods return safe stubbed values.
  FALLBACK_SUGGESTION = "AI unavailable, please try again later."

  def initialize(client: default_client)
    @client = client
  end

  # tasks: array of hashes or ActiveRecord objects responding to id, title, description, due_date
  # returns: array of task ids in priority order
  def prioritize_tasks(tasks)
    return dev_prioritize_tasks(tasks) if Rails.env.development? && ENV["OPENAI_API_KEY"].blank?
    prompt = build_prioritize_prompt(tasks)
    begin
      response_text = chat(prompt)
      parse_id_list(response_text, tasks)
    rescue StandardError
      tasks.map(&:id) # graceful fallback: original order
    end
  end

  # description: string
  # returns: string suggestions
  def suggest_improvements(description)
    return "Sample suggestion" if Rails.env.development? && ENV["OPENAI_API_KEY"].blank?
    prompt = "Suggest improvements for this task description in a freelance context: #{description}"
    begin
      chat(prompt)
    rescue StandardError
      FALLBACK_SUGGESTION
    end
  end

  # description: string
  # returns: hash with priority (1-5) and estimated_hours
  def analyze_task(description)
    return { priority: 3, estimated_hours: 2.0 } if Rails.env.development? && ENV["OPENAI_API_KEY"].blank?
    
    prompt = "Analyze this freelance task and provide:
1. Priority level (1-5, where 5 is most urgent)
2. Estimated hours to complete
3. Brief reasoning

Task: #{description}

Respond in JSON format: {\"priority\": number, \"estimated_hours\": number, \"reasoning\": \"string\"}"
    
    begin
      response = chat(prompt)
      parse_task_analysis(response)
    rescue StandardError
      { priority: 3, estimated_hours: 2.0, reasoning: "Analysis unavailable" }
    end
  end

  # description: string
  # returns: array of subtasks
  def suggest_subtasks(description)
    return ["Sample subtask 1", "Sample subtask 2"] if Rails.env.development? && ENV["OPENAI_API_KEY"].blank?
    
    prompt = "Break down this freelance task into 3-5 specific subtasks. Each subtask should be actionable and clear.

Task: #{description}

Respond with a JSON array of strings: [\"subtask1\", \"subtask2\", \"subtask3\"]"
    
    begin
      response = chat(prompt)
      parse_subtasks(response)
    rescue StandardError
      ["Break down the task into smaller steps", "Review and refine the approach"]
    end
  end

  # description: string, estimated_hours: float
  # returns: hash with suggested_date and reasoning
  def suggest_due_date(description, estimated_hours = nil)
    return { suggested_date: 3.days.from_now.to_date, reasoning: "Standard 3-day buffer" } if Rails.env.development? && ENV["OPENAI_API_KEY"].blank?
    
    prompt = "Suggest a realistic due date for this freelance task:

Task: #{description}
Estimated Hours: #{estimated_hours || 'Not specified'}
Today: #{Date.current}

Consider:
- Task complexity and estimated time
- Buffer for revisions and client feedback
- Reasonable work schedule (not weekends unless urgent)

Respond in JSON: {\"days_from_now\": number, \"reasoning\": \"brief explanation\"}"
    
    begin
      response = chat(prompt)
      parsed = JSON.parse(response)
      days = parsed["days_from_now"]&.to_i || 3
      {
        suggested_date: days.days.from_now.to_date,
        reasoning: parsed["reasoning"] || "AI-suggested timeline"
      }
    rescue StandardError
      { suggested_date: 3.days.from_now.to_date, reasoning: "Default 3-day timeline" }
    end
  end

  private

  def default_client
    OpenAI::Client.new(access_token: ENV["OPENAI_API_KEY"]) # avoids logging token elsewhere
  end

  def chat(prompt)
    # Central chat call. Keep logging minimal to avoid leaking content.
    res = @client.chat(parameters: {
      model: "gpt-4o-mini",
      messages: [
        { role: "system", content: "You are a helpful assistant for a freelancer's kanban board." },
        { role: "user", content: prompt }
      ],
      temperature: 0.2
    })
    res.dig("choices", 0, "message", "content").to_s
  rescue Faraday::TimeoutError, Faraday::ConnectionFailed
    raise StandardError, "timeout"
  rescue OpenAI::Error => _e
    raise StandardError, "openai error"
  end

  def build_prioritize_prompt(tasks)
    serialised = tasks.map do |t|
      {
        id: t.id,
        title: t.respond_to?(:title) ? t.title : t[:title],
        description: t.respond_to?(:description) ? t.description : t[:description],
        due_date: t.respond_to?(:due_date) ? t.due_date : t[:due_date]
      }
    end
    "Prioritize these freelance tasks by urgency and deadline. Return only a comma-separated list of IDs in order. Tasks: #{serialised.to_json}"
  end

  def parse_id_list(text, tasks)
    ids = text.scan(/\d+/).map(&:to_i)
    valid_ids = tasks.map(&:id)
    ids.select { |id| valid_ids.include?(id) }
  end

  def dev_prioritize_tasks(tasks)
    tasks.map(&:id).reverse
  end

  def parse_task_analysis(response)
    # Try to extract JSON from the response
    json_match = response.match(/\{.*\}/m)
    if json_match
      parsed = JSON.parse(json_match[0])
      {
        priority: [1, parsed["priority"].to_i, 5].sort[1], # Clamp between 1-5
        estimated_hours: [0.5, parsed["estimated_hours"].to_f, 100].sort[1], # Clamp between 0.5-100
        reasoning: parsed["reasoning"].to_s
      }
    else
      { priority: 3, estimated_hours: 2.0, reasoning: "Could not parse analysis" }
    end
  rescue JSON::ParserError
    { priority: 3, estimated_hours: 2.0, reasoning: "Invalid JSON response" }
  end

  def parse_subtasks(response)
    # Try to extract JSON array from the response
    json_match = response.match(/\[.*\]/m)
    if json_match
      parsed = JSON.parse(json_match[0])
      parsed.is_a?(Array) ? parsed.map(&:to_s) : ["Break down the task into smaller steps"]
    else
      # Fallback: try to extract list items
      lines = response.split("\n").map(&:strip).reject(&:empty?)
      lines.select { |line| line.match?(/^\d+\.|^[-*]/) }.map { |line| line.gsub(/^\d+\.\s*|^[-*]\s*/, "") }
    end
  rescue JSON::ParserError
    ["Break down the task into smaller steps", "Review and refine the approach"]
  end
end


