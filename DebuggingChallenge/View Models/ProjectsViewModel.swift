import Combine

@MainActor
final class ProjectsViewModel: ObservableObject {
    @Published var projects: [Project] = []
    @Published var isLoading: Bool = false
    let projectService: ProjectService

    init(projectService: ProjectService) {
        self.projectService = projectService
    }

    func loadProjects() async {
        isLoading = true
        let fetchedProjects = await projectService.fetchProjects()
        projects = fetchedProjects
        isLoading = false
    }
}
