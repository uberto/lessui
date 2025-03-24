// PDF Viewer hook for LiveView
const PdfViewer = {
  mounted() {
    // PDF.js is already loaded from our local assets
    this.initPdfViewer();
  },

  initPdfViewer() {
    // Set worker source
    const pdfjsLib = window.pdfjsLib || window['pdfjs-dist/build/pdf'];
    if (!pdfjsLib) {
      console.error('PDF.js library not found!');
      return;
    }
    
    pdfjsLib.GlobalWorkerOptions.workerSrc = '/assets/pdfjs/build/pdf.worker.js';

    // Get PDF URL and page from data attributes
    const pdfUrl = this.el.dataset.pdfUrl;
    const pageNumber = parseInt(this.el.dataset.pdfPage, 10) || 1;
    
    console.log('PDF Viewer initialized with:', { pdfUrl, pageNumber });
    
    if (!pdfUrl) {
      console.error('No PDF URL provided');
      return;
    }
    
    // Get the container element
    const container = this.el.querySelector('#pdf-container');
    if (!container) {
      console.error('PDF container element not found');
      return;
    }

    // Clear any existing content
    container.innerHTML = '<div class="p-4">Loading PDF...</div>';

    // Load the PDF document
    console.log('Loading PDF from URL:', pdfUrl);
    pdfjsLib.getDocument(pdfUrl).promise
      .then(pdfDoc => {
        console.log('PDF loaded successfully, total pages:', pdfDoc.numPages);
        this.pdfDoc = pdfDoc;
        
        // Ensure page number is valid
        const validPageNumber = Math.min(Math.max(1, pageNumber), pdfDoc.numPages);
        
        // Create canvas element
        const canvas = document.createElement('canvas');
        canvas.className = 'pdf-canvas';
        container.innerHTML = '';
        container.appendChild(canvas);
        
        // Render the specified page
        console.log('Rendering page:', validPageNumber);
        this.renderPage(canvas, validPageNumber);
      })
      .catch(error => {
        console.error('Error loading PDF:', error);
        container.innerHTML = `<div class="p-4 text-red-500">Error loading PDF: ${error.message}</div>`;
      });
  },

  renderPage(canvas, pageNumber) {
    // Get the page
    this.pdfDoc.getPage(pageNumber).then(page => {
      console.log('Page loaded successfully:', pageNumber);
      
      // Set scale for responsive viewing
      const viewport = page.getViewport({ scale: 1.0 });
      const container = canvas.parentElement;
      const containerWidth = container.clientWidth;
      const scale = containerWidth / viewport.width;
      const scaledViewport = page.getViewport({ scale });

      console.log('Viewport dimensions:', { 
        original: { width: viewport.width, height: viewport.height },
        scaled: { width: scaledViewport.width, height: scaledViewport.height }
      });

      // Set canvas dimensions
      canvas.height = scaledViewport.height;
      canvas.width = scaledViewport.width;

      // Render PDF page into canvas context
      const ctx = canvas.getContext('2d');
      const renderContext = {
        canvasContext: ctx,
        viewport: scaledViewport
      };

      console.log('Starting render of PDF page');
      const renderTask = page.render(renderContext);
      
      renderTask.promise
        .then(() => {
          console.log('PDF page rendered successfully');
        })
        .catch(error => {
          console.error('Error rendering PDF page:', error);
          canvas.parentElement.innerHTML = `<div class="p-4 text-red-500">Error rendering page ${pageNumber}: ${error.message}</div>`;
        });
    }).catch(error => {
      console.error(`Error getting page ${pageNumber}:`, error);
      canvas.parentElement.innerHTML = `<div class="p-4 text-red-500">Error loading page ${pageNumber}: ${error.message}</div>`;
    });
  },

  updated() {
    // Re-initialize when the hook is updated
    this.initPdfViewer();
  }
};

export default PdfViewer;
