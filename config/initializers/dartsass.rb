Rails.application.config.dartsass.builds = { "custom.scss" => "application.css" }
Rails.application.config.dartsass.build_options << "--quiet"
Rails.application.config.dartsass.build_options << "--load-path=#{Gem::Specification.find_by_name("bootstrap-sass").full_gem_path}/assets/stylesheets"
