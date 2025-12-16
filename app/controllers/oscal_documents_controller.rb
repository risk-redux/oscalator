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
      @oscal_document = OscalDocument.create_or_find_by(oscal_document_params)

      if @oscal_document.save # New Document
        
        content = File.open(params[:oscal_document]).read

        validate(@oscal_document, content)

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

  def validate(oscal_document, content)
    unless content.nil? || content.empty?
      begin
        # Check file type. Naive.
        if oscal_document.file_content_type == 'text/xml' && oscal_document.file_ext == '.xml'
          oscal_document.is_type_okay = true

          # Check XML well-formed.
          nokogiri_object = Nokogiri::XML content

          malforms = nokogiri_object.errors

          if malforms.empty?
            oscal_document.is_well_formed = true

            # Confirm OSCAL `Schema`.
            model = nokogiri_object.root.name
            schema_models = OscalSchema.where(format: "XML").select(:top_node).map { |x| x.top_node }

            if schema_models.include? model
              # Namespace searching.
              version = nokogiri_object.xpath('//xmlns:metadata//xmlns:oscal-version')[0].text

              schema = OscalSchema.where(top_node: model, format: "XML").first
              schema_blob = schema.blob
              schema_doc = Nokogiri::XML::Document.parse(schema_blob)
              schema_object = Nokogiri::XML::Schema.from_document(schema_doc)
              
              errors = schema_object.validate nokogiri_object

              if errors.empty?
                oscal_document.is_schema_valid = true
                oscal_document.oscal_schema_id = schema.id
              else
                oscal_document.is_schema_valid = false

                errors.each do |e|
                  grade = OscalDocumentGrade.new

                  grade.oscal_document_id = oscal_document.id
                  grade.grade_type = "error"
                  grade.title = "OSCAL Schema Validation"
                  grade.body = e

                  grade.save
                end
              end
            else
              oscal_document.is_schema_valid = false

              grade = OscalDocumentGrade.new

              grade.oscal_document_id = oscal_document.id
              grade.grade_type = "error"
              grade.title = "OSCAL Schema Validation"
              grade.body = "Content does not specify a known OSCAL model."

              grade.save
            end
          else
            malforms.each do |m|
              oscal_document.is_well_formed = false
              oscal_document.is_schema_valid = false

              grade = OscalDocumentGrade.new
              
              grade.oscal_document_id = oscal_document.id
              grade.grade_type = "warning"
              grade.title = "Malformed XML"
              grade.body = m

              grade.save
            end
          end
        else
          oscal_document.is_type_okay = false
          oscal_document.is_well_formed = false
          oscal_document.is_schema_valid = false

          grade = OscalDocumentGrade.new

          grade.oscal_document_id = oscal_document.id
          grade.grade_type = "warning"
          grade.title = "Invalid Content"
          grade.body = "Validator currently only supports XML-formatted OSCAL content."

          grade.save
        end
      rescue Exception => exp
        puts "\n\n\n", "Error [General Exception]", exp, "\n\n\n"

        oscal_document.is_type_okay = false
        oscal_document.is_well_formed = false
        oscal_document.is_schema_valid = false

        grade = OscalDocumentGrade.new

        grade.oscal_document_id = oscal_document.id
        grade.grade_type = "error"
        grade.title = "General Exception"
        grade.body = exp

        grade.save
      end
    else
      oscal_document.is_type_okay = false
      oscal_document.is_well_formed = false
      oscal_document.is_schema_valid = false

      grade = OscalDocumentGrade.new
    
      grade.oscal_document_id = oscal_document.id
      grade.grade_type = "error"
      grade.title = "Invalid Content"
      grade.body = "Validator currently only supports XML-formatted OSCAL content."

      grade.save
    end

    oscal_document.save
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

    puts "\n\n\n", "PARAMS", params[:meta], "\n\n\n"

    params.expect(meta: [ 
      :signature, 
      :file_name, 
      :file_ext, 
      :file_content_type, 
      :file_size
    ])
  end
end
