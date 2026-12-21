# frozen_string_literal: true

require 'rails_helper'

describe SpectatorSport::ScriptHelper, type: :helper do
  # Redraw the host application's routes for each example, then restore them.
  after { Rails.application.reload_routes! }

  def draw_routes(&block)
    Rails.application.routes.draw(&block)
  end

  describe "#spectator_sport_script_tags" do
    it "renders the events script tag for the default mount" do
      draw_routes { mount SpectatorSport::Engine, at: "/spectator_sport" }

      expect(helper.spectator_sport_script_tags).to eq('<script defer="defer" src="/spectator_sport/events.js"></script>')
    end

    it "accepts the route name the engine is mounted as" do
      draw_routes { mount SpectatorSport::Engine, at: "/session_recorder", as: :session_recorder }

      expect(helper.spectator_sport_script_tags(mounted_as: :session_recorder)).to include('src="/session_recorder/events.js"')
    end

    it "accepts the route name of an engine mounted within namespaces" do
      draw_routes do
        namespace :foo do
          namespace :bar do
            mount SpectatorSport::Engine, at: "/spectator_sport"
          end
        end
      end

      expect(helper.spectator_sport_script_tags(mounted_as: :foo_bar_spectator_sport)).to include('src="/foo/bar/spectator_sport/events.js"')
    end

    it "passes record options to the recorder with rrweb's camelCase keys" do
      draw_routes { mount SpectatorSport::Engine, at: "/spectator_sport" }

      tag = helper.spectator_sport_script_tags(record_options: { mask_all_inputs: true, maskTextSelector: "*" })

      options = JSON.parse(Nokogiri::HTML.fragment(tag).at("script")["data-record-options"])
      expect(options).to eq("maskAllInputs" => true, "maskTextSelector" => "*")
    end

    it "passes the attributes to keep to the recorder" do
      draw_routes { mount SpectatorSport::Engine, at: "/spectator_sport" }

      tag = helper.spectator_sport_script_tags(keep_attributes: [ :class, "style" ])

      expect(JSON.parse(Nokogiri::HTML.fragment(tag).at("script")["data-keep-attributes"])).to eq(%w[class style])
    end

    it "raises a helpful error when the engine is not mounted as the given name" do
      draw_routes { mount SpectatorSport::Engine, at: "/spectator_sport" }

      expect { helper.spectator_sport_script_tags(mounted_as: :recorder) }
        .to raise_error(ActionController::UrlGenerationError, /SpectatorSport::Engine is not mounted as `recorder`/)
    end
  end
end
