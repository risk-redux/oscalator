class ValidatorController < ApplicationController
  def index
  end

  def validate
    messages = {
      success_messages: [ ],
      warning_messages: [ ],
      failure_messages: [ ]
    }

    unless params[:oscal_document].nil?
      begin
        # Check file type. Naive.
        content_type = ( params[:oscal_document].content_type == 'text/xml' )
        file_type = ( File.extname(params[:oscal_document]) == '.xml' )
        
        if file_type && content_type
          messages[:success_messages].push "File type correct."

          # Check XML well-formed.
          file = File.open(params[:oscal_document]) { |f| Nokogiri::XML(f) }

          malforms = file.errors

          if malforms.empty?
            messages[:success_messages].push "File contains well-formed XML."

            # Confirm OSCAL `Model` type.
            model = file.root.name
            models = OscalModel.select(:xml_node).map { |x| x.xml_node }

            if models.include? model
              # Namespace searching.
              version = file.xpath('//xmlns:metadata//xmlns:oscal-version')[0].text

              # TODO: Validate against OSCAL schema.
              blob = OscalModel.where(xml_node: model).first.oscal_schemas.where(format: "XML").first.blob
              schema_doc = Nokogiri::XML::Document.parse(blob)
              schema = Nokogiri::XML::Schema.from_document(schema_doc)
              
              errors = schema.validate file

              if errors.empty?
                messages[:success_messages].push "Content is valid against `#{ model } [#{ version }]` OSCAL schema!"
              else
                errors.each do |e|
                  messages[:warning_messages].push "OSCAL Schema Validation Error: #{ e }"
                end
              end
            else
              messages[:failure_messages].push "Content does not specify a known OSCAL model."
            end
          else
            malforms.each do |m|
              messages[:failure_messages].push "Malformed XML: #{ m }"
            end
          end
        else
          messages[:failure_messages].push "Validator currently only supports XML-formatted OSCAL content."
        end
      rescue Exception => exp
        messages[:failure_messages].push "ERROR: #{ exp }"
      end
    else
      messages[:failure_messages].push "Validator currently only supports XML-formatted OSCAL content."
    end

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          :messages,
          partial: "validator/shared/alert_panel",
          locals: { messages: messages }
        )
      end

      format.html { redirect_to validator_url }
    end
  end
end
