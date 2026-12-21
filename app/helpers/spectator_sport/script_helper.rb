module SpectatorSport
  module ScriptHelper
    # Pass +mounted_as+ when the engine is mounted with a different +as:+ option
    # or within a namespace, e.g. <tt>mounted_as: :admin_spectator_sport</tt>
    #
    # Pass +record_options+ to configure rrweb's privacy options, e.g.
    # <tt>record_options: { mask_all_inputs: true, mask_text_selector: "*" }</tt>.
    # Keys may be snake_case or rrweb's own camelCase.
    #
    # Pass +keep_attributes+ to mask the value of every other attribute, e.g.
    # <tt>keep_attributes: %w[class style id type]</tt>. rrweb masks text and
    # input values but records attributes such as +title+ and +alt+ as they are.
    def spectator_sport_script_tags(mounted_as: :spectator_sport, record_options: nil, keep_attributes: nil)
      routes = public_send(mounted_as) if respond_to?(mounted_as)
      unless routes.respond_to?(:events_path)
        raise ActionController::UrlGenerationError, "SpectatorSport::Engine is not mounted as `#{mounted_as}`. " \
                                                    "Mount it in config/routes.rb with `mount SpectatorSport::Engine, at: \"/spectator_sport\"`, " \
                                                    "or pass the name it is mounted as, e.g. `spectator_sport_script_tags(mounted_as: :admin_spectator_sport)`."
      end

      data = {}
      data[:record_options] = record_options.transform_keys { |key| key.to_s.camelize(:lower) }.to_json if record_options
      data[:keep_attributes] = keep_attributes.map(&:to_s).to_json if keep_attributes
      tag.script defer: true, src: routes.events_path(format: :js), data: data
    end

    def spectator_sport_tag_recording(tag_value)
      SpectatorSport.deprecator.warn(
        "`spectator_sport_tag_recording` is deprecated and will be removed in a future version. " \
        "Use `spectator_sport_label_recording` instead."
      )
      spectator_sport_label_recording(tag_value)
    end

    def spectator_sport_label_recording(value, key: nil, strategy: :many)
      label_data = { value: value, key: key, strategy: strategy.to_s }
      signed = Rails.application.message_verifier(:spectator_sport_label_recording).generate(label_data)
      tag.meta(name: "spectator-sport-recording-label", content: signed)
    end

    def spectator_sport_stop_recording
      tag.meta(name: "spectator-sport-stop")
    end
  end
end
