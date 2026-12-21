# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Masked recording", type: :system, js: true do
  it "records the page without its text or what was typed" do
    visit "/examples/masked"
    fill_in "Name", with: "Typed secret"

    # Navigate away to trigger pagehide, which flushes events
    visit "/spectator_sport_dashboard"
    expect(page).to have_text("Spectator Sport")

    recorded = SpectatorSport::Event.pluck(:event_data).to_json
    expect(recorded).to include("*")
    expect(recorded).not_to include("Typed secret")
    expect(recorded).not_to include("all text and inputs masked")
  end
end
