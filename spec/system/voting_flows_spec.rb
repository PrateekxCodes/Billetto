require 'rails_helper'

RSpec.describe "VotingFlow", type: :system do
  before do
    driven_by(:rack_test) # Using rack_test for speed in this assignment, can be swapped for selenium
    @event = Event.create!(
      billetto_id: 'browser-test-1',
      title: 'Awesome Browser Event',
      start_date: Time.current + 2.days,
      description: 'See it in the browser!'
    )
  end

  it "shows 'Sign in to vote' for guests" do
    visit root_path
    expect(page).to have_content('Sign in to vote')
    expect(page).to have_button(disabled: true)
  end

  it "allows an authenticated user to upvote" do
    # Mock authentication in the system test
    allow_any_instance_of(Authenticated).to receive(:current_user_id).and_return('user_browser_123')
    allow_any_instance_of(Authenticated).to receive(:user_signed_in?).and_return(true)

    visit root_path
    
    expect(page).to have_content('User: user_browser_123')
    
    within(".bg-white", text: 'Awesome Browser Event') do
      # Find the upvote button (it's the first one in my view)
      first('button[type="submit"]').click
    end

    expect(page).to have_content('Vote recorded!')
    expect(page).to have_content('1') # Upvote count incremented
  end
end
