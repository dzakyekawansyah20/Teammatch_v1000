import React, { useState } from 'react';
import { AdminProvider, useAdmin } from './context/AdminContext';
import { AdminSidebar } from './components/AdminSidebar';
import { AdminTopHeader } from './components/AdminTopHeader';
import { ToastContainer } from './components/ToastContainer';

// Modals
import { ProjectDetailModal } from './components/ProjectDetailModal';
import { TakeDownProjectModal } from './components/TakeDownProjectModal';
import { InterventionModal } from './components/InterventionModal';
import { StudentDetailModal } from './components/StudentDetailModal';
import { CompetitionDetailModal } from './components/CompetitionDetailModal';
import { EditCompetitionModal } from './components/EditCompetitionModal';
import { AddCompetitionModal } from './components/AddCompetitionModal';
import { DeleteCompetitionModal } from './components/DeleteCompetitionModal';
import { PosterModal } from './components/PosterModal';
import { PortfolioReviewModal } from './components/PortfolioReviewModal';

// Views
import { DashboardView } from './views/DashboardView';
import { PortfolioVerificationView } from './views/PortfolioVerificationView';
import { ProjectsView } from './views/ProjectsView';
import { StudentsView } from './views/StudentsView';
import { CompetitionsView } from './views/CompetitionsView';
import { ReportsView } from './views/ReportsView';
import { LoginView } from './views/LoginView';

const AdminContent: React.FC = () => {
  const { activeTab } = useAdmin();
  const [isSidebarOpen, setIsSidebarOpen] = useState(false);

  const renderActiveView = () => {
    switch (activeTab) {
      case 'dashboard':
        return <DashboardView />;
      case 'portfolio-verification':
        return <PortfolioVerificationView />;
      case 'projects':
        return <ProjectsView />;
      case 'students':
        return <StudentsView />;
      case 'competitions':
        return <CompetitionsView />;
      case 'reports':
        return <ReportsView />;
      default:
        return <DashboardView />;
    }
  };

  return (
    <div className="app-layout">
      {/* Sidebar Navigation */}
      <AdminSidebar
        isOpen={isSidebarOpen}
        onClose={() => setIsSidebarOpen(false)}
      />

      {/* Main Content Area */}
      <div className="app-main-area">
        {/* Top Header */}
        <AdminTopHeader
          onToggleSidebar={() => setIsSidebarOpen(!isSidebarOpen)}
        />

        {/* Dynamic View Container */}
        <main className="main-view-container">
          {renderActiveView()}
        </main>

        {/* Modals */}
        <ProjectDetailModal />
        <TakeDownProjectModal />
        <InterventionModal />
        <StudentDetailModal />
        <CompetitionDetailModal />
        <EditCompetitionModal />
        <AddCompetitionModal />
        <DeleteCompetitionModal />
        <PosterModal />
        <PortfolioReviewModal />
        <ToastContainer />
      </div>
    </div>
  );
};

const AdminAppContent: React.FC = () => {
  const { isAuthenticated } = useAdmin();

  if (!isAuthenticated) {
    return <LoginView />;
  }

  return <AdminContent />;
};

export const App: React.FC = () => {
  return (
    <AdminProvider>
      <AdminAppContent />
    </AdminProvider>
  );
};

export default App;
