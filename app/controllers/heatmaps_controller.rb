require 'net/http'

class HeatmapsController < ApplicationController
  skip_before_filter :initialize_layout
  skip_before_filter :bounce_zombies
  skip_before_filter :require_admin

  def show
    zoom = Integer(params[:zoom])
    x = Integer(params[:x])
    y = Integer(params[:y])

    return head(:bad_request) unless zoom.between?(0, 22)

    tile_count = 2 ** zoom
    return head(:bad_request) unless x >= 0 && x < tile_count && y >= 0 && y < tile_count

    uri = URI.parse("http://heatmap:3001/heatmap?zoom=#{zoom}&x=#{x}&y=#{y}")
    http = Net::HTTP.new(uri.host, uri.port)
    http.open_timeout = 2
    http.read_timeout = 15
    response = http.get(uri.request_uri)

    unless response.is_a?(Net::HTTPSuccess)
      Rails.logger.error("Heatmap service returned HTTP #{response.code}")
      return head(:bad_gateway)
    end

    send_data response.body, :type => 'image/png', :disposition => 'inline'
  rescue ArgumentError, TypeError
    head :bad_request
  rescue SocketError, SystemCallError, Timeout::Error => error
    Rails.logger.error("Heatmap service unavailable: #{error.class}: #{error.message}")
    head :bad_gateway
  end
end
