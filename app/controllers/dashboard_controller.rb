# frozen_string_literal: true

class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    @memorials = current_user.memorials.includes(:contributors, :memories, :biographies)
    
    # Redirect to wizard if no memorials yet
    if @memorials.empty?
      redirect_to new_lantern_path and return
    end
    
    # Default to first memorial for single-memorial view
    @memorial = @memorials.first
    
    # Calculate stats
    @stats = {
      contributors_count: @memorial.contributors.count,
      contributors_target: 9,
      sessions_count: @memorial.memories.count,
      total_minutes: (@memorial.memories.sum(:duration_seconds) / 60.0).round
    }
    
    # Recent activity
    @recent_activity = build_activity_feed(@memorial)
  end

  private

  def build_activity_feed(memorial)
    activities = []
    
    # Add memories as activities
    memorial.memories.includes(:contributor).order(created_at: :desc).limit(10).each do |memory|
      activities << {
        type: 'memory',
        user: memory.contributor&.name || 'Someone',
        action: 'recorded a memory',
        timestamp: memory.created_at,
        avatar: nil
      }
    end
    
    # Add biography generations
    memorial.biographies.order(created_at: :desc).limit(3).each do |bio|
      activities << {
        type: 'biography',
        user: 'Lantern',
        action: "generated biography v#{bio.version}",
        timestamp: bio.created_at,
        avatar: nil
      }
    end
    
    activities.sort_by { |a| a[:timestamp] }.reverse.take(10)
  end
end
