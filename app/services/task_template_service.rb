class TaskTemplateService
  TEMPLATES = {
    "web_development" => {
      name: "Web Development Project",
      icon: "💻",
      description: "Full-stack web application development",
      tasks: [
        { title: "Project Setup & Planning", priority: 4, estimated_hours: 2.0, description: "Define requirements, setup development environment" },
        { title: "UI/UX Design & Wireframes", priority: 3, estimated_hours: 4.0, description: "Create user interface designs and wireframes" },
        { title: "Frontend Development", priority: 4, estimated_hours: 8.0, description: "Build responsive user interface" },
        { title: "Backend Development", priority: 4, estimated_hours: 6.0, description: "Develop server-side logic and APIs" },
        { title: "Testing & Bug Fixes", priority: 3, estimated_hours: 3.0, description: "Comprehensive testing and issue resolution" },
        { title: "Deployment & Launch", priority: 5, estimated_hours: 2.0, description: "Deploy to production and go live" }
      ]
    },
    "content_writing" => {
      name: "Content Writing Project",
      icon: "✍️",
      description: "Professional content creation and copywriting",
      tasks: [
        { title: "Research & Topic Analysis", priority: 4, estimated_hours: 1.5, description: "Research target audience and topic" },
        { title: "Content Outline Creation", priority: 3, estimated_hours: 1.0, description: "Structure content with clear outline" },
        { title: "First Draft Writing", priority: 4, estimated_hours: 3.0, description: "Write initial content draft" },
        { title: "Editing & Proofreading", priority: 3, estimated_hours: 1.5, description: "Review and refine content quality" },
        { title: "Final Review & Delivery", priority: 2, estimated_hours: 0.5, description: "Final check and client delivery" }
      ]
    },
    "graphic_design" => {
      name: "Graphic Design Project",
      icon: "🎨",
      description: "Visual design and branding projects",
      tasks: [
        { title: "Client Brief & Requirements", priority: 5, estimated_hours: 1.0, description: "Understand client needs and objectives" },
        { title: "Concept Development", priority: 4, estimated_hours: 2.0, description: "Brainstorm and develop design concepts" },
        { title: "Initial Design Creation", priority: 4, estimated_hours: 4.0, description: "Create first design iterations" },
        { title: "Client Feedback & Revisions", priority: 3, estimated_hours: 2.0, description: "Incorporate client feedback" },
        { title: "Final Design & File Delivery", priority: 2, estimated_hours: 1.0, description: "Finalize and deliver design files" }
      ]
    },
    "mobile_app" => {
      name: "Mobile App Development",
      icon: "📱",
      description: "iOS and Android mobile application development",
      tasks: [
        { title: "App Concept & Planning", priority: 5, estimated_hours: 3.0, description: "Define app features and user flow" },
        { title: "UI/UX Design for Mobile", priority: 4, estimated_hours: 6.0, description: "Design mobile-first user interface" },
        { title: "Core App Development", priority: 5, estimated_hours: 12.0, description: "Build main app functionality" },
        { title: "Testing & Optimization", priority: 4, estimated_hours: 4.0, description: "Test on devices and optimize performance" },
        { title: "App Store Submission", priority: 3, estimated_hours: 2.0, description: "Prepare and submit to app stores" }
      ]
    },
    "marketing_campaign" => {
      name: "Marketing Campaign",
      icon: "📈",
      description: "Digital marketing and promotional campaigns",
      tasks: [
        { title: "Campaign Strategy & Planning", priority: 5, estimated_hours: 2.0, description: "Define campaign goals and target audience" },
        { title: "Content Creation", priority: 4, estimated_hours: 4.0, description: "Create marketing materials and copy" },
        { title: "Campaign Launch & Setup", priority: 4, estimated_hours: 2.0, description: "Set up advertising platforms and tracking" },
        { title: "Monitor & Optimize", priority: 3, estimated_hours: 3.0, description: "Track performance and make adjustments" },
        { title: "Results Analysis & Report", priority: 2, estimated_hours: 1.5, description: "Analyze results and create final report" }
      ]
    },
    "ecommerce_store" => {
      name: "E-commerce Store",
      icon: "🛒",
      description: "Online store setup and configuration",
      tasks: [
        { title: "Store Planning & Requirements", priority: 5, estimated_hours: 2.0, description: "Define product catalog and features" },
        { title: "Store Design & Branding", priority: 4, estimated_hours: 5.0, description: "Create store design and brand identity" },
        { title: "Product Setup & Configuration", priority: 4, estimated_hours: 4.0, description: "Add products and configure store settings" },
        { title: "Payment & Shipping Setup", priority: 5, estimated_hours: 3.0, description: "Configure payment gateways and shipping" },
        { title: "Testing & Launch", priority: 3, estimated_hours: 2.0, description: "Test store functionality and go live" }
      ]
    },
    "consulting_project" => {
      name: "Consulting Project",
      icon: "🎯",
      description: "Business consulting and advisory services",
      tasks: [
        { title: "Discovery & Assessment", priority: 5, estimated_hours: 4.0, description: "Analyze current situation and challenges" },
        { title: "Research & Analysis", priority: 4, estimated_hours: 6.0, description: "Conduct market and competitive research" },
        { title: "Strategy Development", priority: 5, estimated_hours: 5.0, description: "Develop recommendations and action plan" },
        { title: "Presentation Preparation", priority: 3, estimated_hours: 3.0, description: "Create client presentation materials" },
        { title: "Implementation Support", priority: 2, estimated_hours: 4.0, description: "Support client with implementation" }
      ]
    }
  }.freeze

  def self.available_templates
    return [] unless defined?(TEMPLATES)
    
    begin
      TEMPLATES.map do |key, template|
        {
          "key" => key.to_s,
          "name" => template[:name].to_s,
          "icon" => template[:icon].to_s,
          "description" => template[:description].to_s,
          "task_count" => template[:tasks]&.length || 0,
          "total_hours" => template[:tasks]&.sum { |t| t[:estimated_hours] || 0 } || 0
        }
      end
    rescue => e
      Rails.logger.error "TaskTemplateService error: #{e.message}"
      []
    end
  end

  def self.create_from_template(board, template_key, list_title = "To Do")
    template = TEMPLATES[template_key]
    return false unless template

    # Find or create the target list
    target_list = board.lists.find_or_create_by(title: list_title) do |list|
      list.position = board.lists.count + 1
    end

    # Create tasks from template
    template[:tasks].each_with_index do |task_data, index|
      target_list.cards.create!(
        title: task_data[:title],
        priority: task_data[:priority],
        estimated_hours: task_data[:estimated_hours],
        position: index + 1,
        description: task_data[:description] || "Generated from #{template[:name]} template"
      )
    end

    true
  end

  # AI-powered custom template generation
  def self.generate_custom_template(project_description)
    return sample_custom_template if Rails.env.development? && ENV["OPENAI_API_KEY"].blank?

    service = AiAgentService.new
    prompt = "Create a professional project breakdown for: #{project_description}
    
    Break this into 4-6 logical tasks with realistic time estimates.
    Consider the typical workflow and dependencies.
    
    Return ONLY valid JSON in this exact format:
    {
      \"tasks\": [
        {
          \"title\": \"Clear, actionable task name\",
          \"description\": \"Brief description of what this task involves\",
          \"priority\": 3,
          \"estimated_hours\": 2.5
        }
      ]
    }
    
    Priority scale: 1=Low, 2=Medium, 3=High, 4=Urgent, 5=Critical
    Hours should be realistic (0.5 to 12.0 max per task)"

    begin
      response = service.send(:chat, prompt)
      # Clean response - remove any markdown formatting
      clean_response = response.gsub(/```json\n?|```\n?/, '').strip
      
      parsed = JSON.parse(clean_response)
      tasks = parsed["tasks"]
      
      if tasks.is_a?(Array) && tasks.length > 0
        # Validate and clean each task
        valid_tasks = tasks.map do |task|
          next unless task.is_a?(Hash)
          
          {
            title: task["title"]&.to_s&.strip,
            description: task["description"]&.to_s&.strip,
            priority: [task["priority"].to_i, 1].max.clamp(1, 5),
            estimated_hours: [task["estimated_hours"].to_f, 0.5].max.clamp(0.5, 12.0)
          }
        end.compact.select { |task| task[:title].present? }
        
        valid_tasks.any? ? valid_tasks : sample_custom_template
      else
        sample_custom_template
      end
    rescue JSON::ParserError, StandardError => e
      Rails.logger.warn "AI template generation failed: #{e.message}"
      sample_custom_template
    end
  end
  
  # Create board from custom AI template
  def self.create_from_custom_template(board, project_description, list_title = "To Do")
    custom_tasks = generate_custom_template(project_description)
    
    # Find or create the target list
    target_list = board.lists.find_or_create_by(title: list_title) do |list|
      list.position = board.lists.count + 1
    end

    # Create tasks from AI-generated template
    custom_tasks.each_with_index do |task_data, index|
      target_list.cards.create!(
        title: task_data[:title],
        description: task_data[:description],
        priority: task_data[:priority],
        estimated_hours: task_data[:estimated_hours],
        position: index + 1
      )
    end

    true
  rescue StandardError => e
    Rails.logger.error "Custom template creation failed: #{e.message}"
    false
  end

  private

  def self.sample_custom_template
    [
      { title: "Project Planning & Setup", description: "Define requirements and set up project structure", priority: 4, estimated_hours: 2.0 },
      { title: "Main Development Work", description: "Core implementation and feature development", priority: 5, estimated_hours: 6.0 },
      { title: "Testing & Quality Check", description: "Comprehensive testing and quality assurance", priority: 3, estimated_hours: 2.0 },
      { title: "Final Delivery", description: "Final review and project delivery", priority: 2, estimated_hours: 1.0 }
    ]
  end
end
