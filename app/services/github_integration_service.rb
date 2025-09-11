class GithubIntegrationService
  # Imports GitHub issues into a board and optionally enhances them with AI.
  # Store user tokens securely (encrypted column) and keep API errors user-friendly.
  GITHUB_API = "https://api.github.com".freeze

  def initialize(user)
    @user = user
  end

  # Smart Issue Sync - One-click import with AI enhancement
  def sync_issues_to_board(repo_name, board)
    issues = fetch_issues(repo_name)
    synced_cards = []
    
    issues.each do |issue|
      # Skip if already imported
      next if card_exists_for_issue?(board, issue[:id])
      
      card = create_card_from_issue(issue, board)
      enhance_card_with_ai(card) if card
      synced_cards << card if card
    end
    
    synced_cards
  rescue => e
    Rails.logger.error "Smart Issue Sync failed: #{e.message}"
    []
  end

  def fetch_issues(repo_name)
    token = @user.github_token
    raise "Missing token" if token.blank?

    conn = Faraday.new(url: GITHUB_API) do |f|
      f.request :url_encoded
      f.response :json
      f.adapter Faraday.default_adapter
    end

    response = conn.get("/repos/#{repo_name}/issues") do |req|
      req.headers["Authorization"] = "token #{token}"
      req.headers["Accept"] = "application/vnd.github+json"
    end

    case response.status
    when 200
      response.body.select { |i| i["pull_request"].nil? }.map do |issue|
        {
          id: issue["id"],
          number: issue["number"],
          title: issue["title"],
          body: issue["body"].to_s,
          labels: issue["labels"]&.map { |l| l["name"] } || [],
          state: issue["state"],
          created_at: issue["created_at"],
          updated_at: issue["updated_at"]
        }
      end
    when 401
      raise "Invalid GitHub token"
    when 403
      raise "GitHub API limit reached, try later"
    else
      raise "GitHub API error (status #{response.status})"
    end
  rescue Faraday::Error => e
    raise "GitHub API error: #{e.class.name}"
  end

  private

  def card_exists_for_issue?(board, github_issue_id)
    board.lists.joins(:cards).where(
      cards: { notes: "GitHub Issue ##{github_issue_id}" }
    ).exists?
  end

  def create_card_from_issue(issue, board)
    # Find or create "Imported" list
    imported_list = board.lists.find_or_create_by(title: "Imported from GitHub") do |list|
      list.position = board.lists.count + 1
    end

    # Create card with GitHub issue data
    card = imported_list.cards.create!(
      title: "##{issue[:number]} #{issue[:title]}",
      description: issue[:body].present? ? issue[:body][0..500] : "Imported from GitHub",
      notes: "GitHub Issue ##{issue[:id]}",
      position: imported_list.cards.count + 1
    )

    # Simple label-based priority mapping
    card.priority = map_labels_to_priority(issue[:labels])
    card.save!
    
    card
  rescue => e
    Rails.logger.error "Failed to create card from issue #{issue[:id]}: #{e.message}"
    nil
  end

  def enhance_card_with_ai(card)
    return unless card.description.present?
    
    # Use existing AI service to analyze the task
    ai_service = AiAgentService.new
    analysis = ai_service.analyze_task(card.description)
    
    # Update card with AI insights
    card.update!(
      priority: analysis[:priority] || card.priority,
      estimated_hours: analysis[:estimated_hours]
    )
  rescue => e
    Rails.logger.error "AI enhancement failed for card #{card.id}: #{e.message}"
  end

  def map_labels_to_priority(labels)
    return 3 if labels.empty? # Default priority
    
    # Simple label-based priority mapping
    priority_map = {
      'critical' => 5, 'urgent' => 5, 'high' => 4,
      'bug' => 4, 'enhancement' => 3, 'feature' => 3,
      'documentation' => 2, 'good first issue' => 1
    }
    
    labels.each do |label|
      mapped_priority = priority_map[label.downcase]
      return mapped_priority if mapped_priority
    end
    
    3 # Default priority
  end
end


