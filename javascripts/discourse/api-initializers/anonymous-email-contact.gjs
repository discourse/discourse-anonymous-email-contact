import { apiInitializer } from "discourse/lib/api";
import AnonymousEmailContact from "../components/anonymous-email-contact";

export default apiInitializer((api) => {
  api.renderInOutlet(
    "user-card-below-message-button",
    <template><AnonymousEmailContact @user={{@outletArgs.user}} /></template>
  );

  api.renderInOutlet(
    "user-profile-controls",
    <template><AnonymousEmailContact @user={{@outletArgs.model}} /></template>
  );
});
