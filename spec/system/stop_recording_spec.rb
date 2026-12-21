# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Stop recording", type: :system, js: true do
  it "does not record when stop recording tag is present" do
    expect {
      visit "/examples/stopped"
      visit "/spectator_sport_dashboard"
    }.not_to change { SpectatorSport::Recording.count }
  end

  it "resumes recording after navigating away from a stopped page" do
    visit "/examples/stopped"
    visit "/examples"

    # Navigate away to trigger pagehide, which flushes events
    visit "/spectator_sport_dashboard"
    expect(page).to have_text("Spectator Sport")

    expect(SpectatorSport::Recording.count).to be > 0
  end

  it "records nothing of a page that stops recording when it replaces the current page in place" do
    visit "/examples"

    # Swap the body in one mutation, as Turbo Drive does on a visit
    page.execute_script(<<~JS)
      const body = document.createElement("body");
      body.innerHTML = '<meta name="spectator-sport-stop"><p>Stopped page content</p>';
      document.body.replaceWith(body);
    JS
    expect(page).to have_text("Stopped page content")

    visit "/spectator_sport_dashboard"
    expect(page).to have_text("Spectator Sport")

    expect(SpectatorSport::Recording.count).to be > 0
    expect(SpectatorSport::Event.all.map { |event| event.event_data.to_json }.join).not_to include("Stopped page content")
  end
end
