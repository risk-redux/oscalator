class OscalDocumentsController < ApplicationController
before_action :set_oscal_document, only: %i[ show destroy ]

  def index
    @oscal_documents = OscalDocument.all
  end

  def show
  end

  def new
    @oscal_document = OscalDocument.new
  end

  def create
    begin
      # @oscal_document = OscalDocument.new(oscal_document_params)
      @oscal_document = OscalDocument.create_or_find_by(oscal_document_params)

      if @oscal_document.save # New Document
        redirect_to oscal_document_path @oscal_document[:id]
      else # Retrieved Document
        signature = oscal_document_params[:signature]
        document = OscalDocument.find_by(signature: signature)

        redirect_to oscal_document_path document
      end
    rescue Exception => exp
      puts "\n\n\n", exp, "\n\n\n"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @oscal_document.destroy
    
    redirect_to oscal_documents_path
  end

  private

  # ############################################################################
  # I'm keeping these methods in the Controller because I never intend on saving
  # the uploaded file content to the database. Otherwise I would've moved all 
  # this code into the OscalDocument model.
  # ############################################################################

  def file_type
  end

  def is_approved_file_type?
  end

  def is_well_formed?
  end

  def schema
  end

  def is_schema_valid?
  end

  def signature(content)
    Digest::SHA256.hexdigest content
  end

  def validate(oscal_document)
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

  def set_oscal_document
    @oscal_document = OscalDocument.find(params[:id])
  end

  def oscal_document_params
    content = File.open(params[:oscal_document]).read

    file_name = params[:oscal_document].original_filename.downcase
    file_ext = File.extname(params[:oscal_document]).downcase
    file_content_type = params[:oscal_document].content_type.downcase
    file_size = content.bytesize

    params[:meta] = { }
    params[:meta][:signature] = signature(content)
    params[:meta][:file_name] = file_name
    params[:meta][:file_ext] = file_ext
    params[:meta][:file_content_type] = file_content_type
    params[:meta][:file_size] = file_size
    # params[:meta][:all_the_other_attributes] = STUFF

    params.expect(meta: [ :signature, :file_name, :file_ext, :file_content_type, :file_size ])
  end
end
