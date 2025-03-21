class ApplicationMailer < ActionMailer::Base
  if Rails.env.production?
    default(
      from: "Words to the Song <noreply@mg.wordstothesong.com>",
      "Message-ID" => lambda { "<#{SecureRandom.uuid}@mg." \
        "#{Rails.application.config.x.base_url}>" }
    )
  end
  layout "mailer"
end
