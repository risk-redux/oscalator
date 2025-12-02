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

  def signature(content)
    Digest::SHA256.hexdigest content
  end

  def validate(file_ext, file_content_type, content)
    block = {
      oscal_schema_id: nil,
      is_type_okay: nil,
      is_well_formed: nil,
      is_schema_valid: nil,
      messages: [ ]
    }

    unless content.nil? || content.empty?
      begin
        # Check file type. Naive.
        if file_content_type == 'text/xml' && file_ext == '.xml'
          block[:is_type_okay] = true

          # Check XML well-formed.
          nokogiri_object = Nokogiri::XML content

          malforms = nokogiri_object.errors

          if malforms.empty?
            block[:is_well_formed] = true

            # Confirm OSCAL `Model` type.
            model = nokogiri_object.root.name
            models = OscalModel.select(:xml_node).map { |x| x.xml_node }

            if models.include? model
              # Namespace searching.
              version = nokogiri_object.xpath('//xmlns:metadata//xmlns:oscal-version')[0].text

              # TODO: Validate against OSCAL schema.
              schema_blob = OscalModel.where(xml_node: model).first.oscal_schemas.where(format: "XML").first.blob
              schema_doc = Nokogiri::XML::Document.parse(schema_blob)
              schema = Nokogiri::XML::Schema.from_document(schema_doc)
              
              errors = schema.validate nokogiri_object

              if errors.empty?
                block[:is_schema_valid] = true
              else
                block[:is_schema_valid] = false

                errors.each do |e|
                  block[:messages].push "Error [OSCAL Schema Validation]: #{ e }"
                end
              end
            else
              block[:is_schema_valid] = false

              block[:messages].push "Error [OSCAL Schema Validation]: Content does not specify a known OSCAL model."
            end
          else
            malforms.each do |m|
              block[:is_well_formed] = false
              block[:is_schema_valid] = false

              block[:messages].push "Error [Malformed XML]: #{ m }"
            end
          end
        else
          block[:is_type_okay] = false
          block[:is_well_formed] = false
          block[:is_schema_valid] = false

          block[:messages].push "Error [Invalid Content]: Validator currently only supports XML-formatted OSCAL content."
        end
      rescue Exception => exp
        block[:is_type_okay] = false
        block[:is_well_formed] = false
        block[:is_schema_valid] = false

        block[:messages].push "Error [General Exception]: #{ exp }"
      end
    else
      block[:is_type_okay] = false
      block[:is_well_formed] = false
      block[:is_schema_valid] = false

      block[:messages].push "Error [Invalid Content]: Validator currently only supports XML-formatted OSCAL content."
    end

    return block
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
    params[:meta] = params[:meta].merge validate(file_ext, file_content_type, content)
    # params[:meta][:all_the_other_attributes] = STUFF

    puts "\n\n\n", "PARAMS", params[:meta], "\n\n\n"

    params.expect(meta: [ 
      :signature, 
      :file_name, 
      :file_ext, 
      :file_content_type, 
      :file_size,
      :oscal_schema_id,
      :is_type_okay,
      :is_well_formed,
      :is_schema_valid,
      messages: [ ]
    ])
  end
end
