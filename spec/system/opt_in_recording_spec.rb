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

  it "records nothing of a page that replaces an opted-in page in place" do
    visit "/examples/opt_in_marked"
    expect(page).to have_text("This page opts in")

    # Swap the body in one mutation, as Turbo Drive does on a visit
    page.execute_script(<<~JS)
      const body = document.createElement("body");
      body.innerHTML = "<p>Unmarked page content</p>";
      document.body.replaceWith(body);
    JS
    expect(page).to have_text("Unmarked page content")

    visit "/spectator_sport_dashboard"
    expect(page).to have_text("Spectator Sport")

    expect(SpectatorSport::Recording.count).to be > 0
    expect(SpectatorSport::Event.all.map { |event| event.event_data.to_json }.join).not_to include("Unmarked page content")
  end
end
