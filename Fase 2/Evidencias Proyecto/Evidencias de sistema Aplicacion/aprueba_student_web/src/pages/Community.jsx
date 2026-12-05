import SectionHeader from '../components/SectionHeader';
import { useLocation, useSearchParams } from 'react-router-dom';
import { useTheme } from '../context/useTheme';
import SocialFeed from '../components/SocialFeed';

export default function Community() {
  const { t } = useTheme();
  const [params] = useSearchParams();
  const questionId = params.get('questionId');
  const { state } = useLocation();
  const question = state?.sharedQuestion?.id === questionId ? state.sharedQuestion : null;
  return <div className="social-page"><SectionHeader icon="chat" title={t.community.title}>{t.community.subtitle}</SectionHeader><SocialFeed key={questionId || "public"} questionId={questionId} questionPreview={question} /></div>;
}
