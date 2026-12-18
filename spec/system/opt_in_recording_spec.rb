# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Opt-in recording", type: :system, js: true do
  it "does not record a page that does not opt in" do
    expect {
      visit "/examples/opt_in_unmarked"
      visit "/spectator_sport_dashboard"
    }.not_to change { SpectatorSport::Recording.count }
  end

  it "records a page that opts in" do
    visit "/examples/opt_in_marked"

    # Navigate away to trigger pagehide, which flushes events
    visit "/spectator_sport_dashboard"
    expect(page).to have_text("Spectator Sport")

    expect(SpectatorSport::Recording.count).to be > 0
  end
end
