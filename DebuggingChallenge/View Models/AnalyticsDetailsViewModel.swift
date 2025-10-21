import Combine

@MainActor
final class AnalyticsDetailsViewModel: ObservableObject {
    @Published var recentProjects: [Project] = []
    @Published var isLoading: Bool = false
    let projectService: ProjectService

    init(projectService: ProjectService) {
        self.projectService = projectService
    }

    func loadRecentProjects() async {
        isLoading = true
        let projects = await projectService.fetchProjects()
        self.recentProjects = projects
        self.isLoading = false
    }
}

