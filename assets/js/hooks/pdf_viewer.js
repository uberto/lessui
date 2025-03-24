// PDF Viewer hook for LiveView
const PdfViewer = {
  mounted() {
    // PDF.js is already loaded from our local assets
    this.initPdfViewer();
    
    // Set up event listeners for navigation controls
    this.setupEventListeners();
  },
  
  setupEventListeners() {
    // Previous page button
    const prevButton = this.el.querySelector('#prev-page');
    if (prevButton) {
      prevButton.addEventListener('click', () => this.changePage(-1));
    }
    
    // Next page button
    const nextButton = this.el.querySelector('#next-page');
    if (nextButton) {
      nextButton.addEventListener('click', () => this.changePage(1));
    }
    
    // Page input field
    const pageInput = this.el.querySelector('#page-num');
    const totalPages = this.el.querySelector('#page-count');
    
    if (pageInput) {
      pageInput.addEventListener('change', (e) => {
        const pageNumber = parseInt(e.target.value, 10);
        if (!isNaN(pageNumber) && this.pdfDoc && pageNumber >= 1 && pageNumber <= this.pdfDoc.numPages) {
          this.goToPage(pageNumber);
        }
      });
    }
  },
  
  changePage(offset) {
    if (!this.pdfDoc || !this.currentPage) return;
    
    const newPage = this.currentPage + offset;
    if (newPage >= 1 && newPage <= this.pdfDoc.numPages) {
      this.goToPage(newPage);
    }
  },
  
  goToPage(pageNumber) {
    if (!this.pdfDoc) return;
    
    this.currentPage = pageNumber;
    
    // Update page input
    const pageInput = this.el.querySelector('#page-num');
    if (pageInput) {
      pageInput.value = pageNumber;
    }
    
    // Get the container and clear it
    const container = this.el.querySelector('#pdf-container');
    if (!container) return;
    
    // Create canvas element
    const canvas = container.querySelector('canvas') || document.createElement('canvas');
    if (!canvas.parentElement) {
      canvas.className = 'pdf-canvas';
      container.innerHTML = '';
      container.appendChild(canvas);
    }
    
    // Render the specified page
    console.log('Rendering page:', pageNumber);
    this.renderPage(canvas, pageNumber);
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
    this.currentPage = pageNumber;
    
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
        
        // Update total pages display
        const pageCount = this.el.querySelector('#page-count');
        if (pageCount) {
          pageCount.textContent = pdfDoc.numPages;
        }
        
        // Update current page input
        const pageInput = this.el.querySelector('#page-num');
        if (pageInput) {
          pageInput.value = pageNumber;
          pageInput.max = pdfDoc.numPages;
        }
        
        // Ensure page number is valid
        const validPageNumber = Math.min(Math.max(1, pageNumber), pdfDoc.numPages);
        this.currentPage = validPageNumber;
        
        // Go to the specified page
        this.goToPage(validPageNumber);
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
